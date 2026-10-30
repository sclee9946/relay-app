package com.relay.service;

import org.springframework.stereotype.Component;

import java.util.List;
import java.util.stream.Collectors;

/**
 * ColumnMetadataService 로 얻은 컬럼 목록을 이용해 SELECT / INSERT / UPDATE 문자열을 동적으로 조립한다.
 * 어떤 업무 테이블의 컬럼명도 이 클래스 안에는 존재하지 않는다 (요구사항 7, 28).
 *
 * 컬럼 메타데이터는 오로지 ALL_TAB_COLUMNS 만 사용한다 (ALL_CONSTRAINTS/ALL_CONS_COLUMNS 미사용).
 * 수급 IF 테이블 / 중계 연계 테이블은 모두 IF_SEQ, 원본컬럼, FLAG, OCCRNC_DT, SUCCESS_YN 구조이다.
 *
 * 하루 수백만 건이 쌓이는 테이블도 처리할 수 있도록, 조회 SQL 은 전체를 한 번에 읽지 않고
 * "IF_SEQ > 마지막으로 처리한 IF_SEQ" 조건(키셋 페이징)으로 청크 단위만큼 읽도록 조립한다.
 */
@Component
public class DynamicSqlBuilder {

    // ------------------------------------------------------------------
    // 수급 -> 중계
    // ------------------------------------------------------------------

    /**
     * 수급 IF 테이블에서 "전날 00:00 ~ 금일 00:00" 범위의 미처리(SUCCESS_YN='N') 이벤트를
     * IF_SEQ ASC 순으로 청크 크기만큼만 조회하는 SELECT 문 (Tibero ROWNUM 기반 Top-N).
     * (요구사항 14 - 하한/상한 모두 명세 그대로 사용, 임의로 범위를 넓히지 않는다)
     * 바인딩 순서: startDt, endDt, lastIfSeq(이 값보다 큰 IF_SEQ 만 조회), chunkSize
     */
    public String buildIfEventChunkSelect(String ifTableName, List<String> businessColumns) {
        String colList = String.join(", ", businessColumns);
        return "SELECT * FROM ("
                + "SELECT IF_SEQ, " + colList + ", FLAG, OCCRNC_DT "
                + "FROM " + ifTableName + " "
                + "WHERE OCCRNC_DT >= ? "
                + "AND OCCRNC_DT < ? "
                + "AND SUCCESS_YN = 'N' "
                + "AND IF_SEQ > ? "
                + "ORDER BY IF_SEQ ASC"
                + ") WHERE ROWNUM <= ? ORDER BY IF_SEQ ASC";
    }

    /** 수급 IF 테이블의 SUCCESS_YN 을 'Y' 로 갱신하는 UPDATE 문 (요구사항 17) */
    public String buildSourceSuccessYnUpdate(String ifTableName) {
        return "UPDATE " + ifTableName + " SET SUCCESS_YN = 'Y' WHERE IF_SEQ = ?";
    }

    /**
     * 중계 DB 연계 테이블 INSERT 문.
     * 연계 테이블 역시 IF_SEQ, 원본컬럼, FLAG, OCCRNC_DT, SUCCESS_YN 구조를 그대로 가지므로,
     * 최초 적재 시 SUCCESS_YN 은 'N' 으로 넣는다.
     *
     * 청크를 JDBC 배치로 한 번에 넣기 때문에, 이미 적재된 IF_SEQ 가 섞여 있어도 배치 전체가 실패하지 않도록
     * ON DUPLICATE KEY UPDATE IF_SEQ = IF_SEQ (아무것도 바꾸지 않는 no-op) 를 사용한다.
     * PK(IF_SEQ) 충돌만 건너뛰고, 그 외의 오류(길이 초과 등)는 INSERT IGNORE 와 달리 그대로 예외가 발생한다.
     * 바인딩 순서: IF_SEQ, 업무컬럼..., FLAG, OCCRNC_DT, SUCCESS_YN
     */
    public String buildRelayInsert(String ifTableName, List<String> businessColumns) {
        String colList = String.join(", ", businessColumns);
        String placeholders = businessColumns.stream().map(c -> "?").collect(Collectors.joining(", "));
        return "INSERT INTO " + ifTableName + " (IF_SEQ, " + colList + ", FLAG, OCCRNC_DT, SUCCESS_YN) "
                + "VALUES (?, " + placeholders + ", ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE IF_SEQ = IF_SEQ";
    }

    // ------------------------------------------------------------------
    // 중계 -> 수급
    // ------------------------------------------------------------------

    /**
     * 중계 DB 연계 테이블에서 OCCRNC_DT 와 무관하게 미처리(SUCCESS_YN='N') 이벤트를
     * IF_SEQ ASC 순으로 청크 크기만큼만 조회하는 SELECT 문 (MariaDB LIMIT).
     * 바인딩 순서: lastIfSeq(이 값보다 큰 IF_SEQ 만 조회), chunkSize
     */
    public String buildRelayChunkSelect(String ifTableName, List<String> businessColumns) {
        String colList = String.join(", ", businessColumns);
        return "SELECT IF_SEQ, " + colList + ", FLAG, OCCRNC_DT "
                + "FROM " + ifTableName + " "
                + "WHERE SUCCESS_YN = 'N' "
                + "AND IF_SEQ > ? "
                + "ORDER BY IF_SEQ ASC "
                + "LIMIT ?";
    }

    /** 중계 DB 연계 테이블의 SUCCESS_YN 을 'Y' 로 갱신 (수급 적재 완료 표시, 삭제는 타시스템에서 수행) */
    public String buildRelaySuccessYnUpdate(String ifTableName) {
        return "UPDATE " + ifTableName + " SET SUCCESS_YN = 'Y' WHERE IF_SEQ = ?";
    }

    /**
     * 수급 IF 테이블 INSERT 문. SUCCESS_YN 은 신규 이벤트이므로 'N' 으로 적재한다.
     * 바인딩 순서: IF_SEQ, 업무컬럼..., FLAG, OCCRNC_DT
     */
    public String buildSourceIfInsert(String ifTableName, List<String> businessColumns) {
        String colList = String.join(", ", businessColumns);
        String placeholders = businessColumns.stream().map(c -> "?").collect(Collectors.joining(", "));
        return "INSERT INTO " + ifTableName + " (IF_SEQ, " + colList + ", FLAG, OCCRNC_DT, SUCCESS_YN) "
                + "VALUES (?, " + placeholders + ", ?, ?, 'N')";
    }
}
