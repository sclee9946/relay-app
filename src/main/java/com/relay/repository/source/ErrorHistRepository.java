package com.relay.repository.source;

import com.relay.config.RelayAppProperties;
import com.relay.domain.ErrorHist;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;

@Repository
public class ErrorHistRepository {

    private final JdbcTemplate sourceJdbcTemplate;
    private final String tableName;
    private final String sequenceName;

    public ErrorHistRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate,
                                RelayAppProperties props) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
        this.tableName = props.getHistory().getErrorHistTable();
        // sql/history_tables_ddl.sql 의 시퀀스 명명 규칙(테이블명 + _SEQ)과 일치
        this.sequenceName = tableName + "_SEQ";
    }

    /** 민감한 접속정보(계정/비밀번호/커넥션 문자열)는 errorMsg 에 절대 포함시키지 않는다 (요구사항 21) */
    public void insert(ErrorHist hist) {
        // ERROR_SEQ 는 NOT NULL PK 이므로 트리거에 의존하지 않고 시퀀스를 직접 채번해서 명시적으로 넣는다.
        Number seqVal = sourceJdbcTemplate.queryForObject(
                "SELECT " + sequenceName + ".NEXTVAL FROM DUAL", Number.class);
        long errorSeq = seqVal.longValue();

        String sql = "INSERT INTO " + tableName + " (ERROR_SEQ, BATCH_ID, TABLE_NM, ERROR_CD, ERROR_MSG, ERROR_DT) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        sourceJdbcTemplate.update(sql,
                errorSeq, hist.getBatchId(), hist.getTableNm(), hist.getErrorCd(), hist.getErrorMsg(),
                Timestamp.valueOf(hist.getErrorDt()));
    }
}
