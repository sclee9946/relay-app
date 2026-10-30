package com.relay.repository.source;

import com.relay.domain.IfEventRow;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * 중계 DB 연계 테이블의 데이터를 수급 원본 업무 테이블(TB_OIL_PRICE_INFO 등)에 반영한다. (요구사항 19)
 * 대상 행 식별 키는 IF_SEQ 이다 (ColumnMetadataService.getRowKeyColumns 참고).
 * IF_SEQ 는 IfEventRow 의 businessColumns 맵이 아닌 전용 필드에 있으므로, 여기서 특별히 처리한다.
 */
@Repository
public class SourceBusinessTableRepository {

    private final JdbcTemplate sourceJdbcTemplate;

    public SourceBusinessTableRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
    }

    public int insert(String insertSql, List<String> businessColumns, IfEventRow row) {
        Object[] args = businessColumns.stream().map(row::getColumn).toArray();
        return sourceJdbcTemplate.update(insertSql, args);
    }

    public int update(String updateSql, List<String> businessColumns, List<String> keyColumns, IfEventRow row) {
        List<Object> args = new java.util.ArrayList<>();
        businessColumns.stream()
                .filter(c -> !containsIgnoreCase(keyColumns, c))
                .forEach(c -> args.add(row.getColumn(c)));
        keyColumns.forEach(c -> args.add(resolveKeyValue(c, row)));
        return sourceJdbcTemplate.update(updateSql, args.toArray());
    }

    public int delete(String deleteSql, List<String> keyColumns, IfEventRow row) {
        Object[] args = keyColumns.stream().map(c -> resolveKeyValue(c, row)).toArray();
        return sourceJdbcTemplate.update(deleteSql, args);
    }

    /** 키 컬럼이 IF_SEQ 인 경우 IfEventRow 전용 필드에서, 그 외는 업무 컬럼 맵에서 값을 가져온다. */
    private Object resolveKeyValue(String keyColumn, IfEventRow row) {
        if ("IF_SEQ".equalsIgnoreCase(keyColumn)) {
            return row.getIfSeq();
        }
        return row.getColumn(keyColumn);
    }

    private boolean containsIgnoreCase(List<String> list, String value) {
        return list.stream().anyMatch(v -> v.equalsIgnoreCase(value));
    }
}

