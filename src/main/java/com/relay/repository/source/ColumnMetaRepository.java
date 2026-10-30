package com.relay.repository.source;

import com.relay.config.RelayAppProperties;
import com.relay.domain.ColumnMeta;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Tibero 의 ALL_TAB_COLUMNS 데이터 딕셔너리를 조회하여 특정 테이블의 컬럼 목록을 동적으로 얻는다.
 * (요구사항 7, 28 - Java 소스에 특정 업무 테이블의 컬럼명을 하드코딩하지 않는다)
 *
 * 컬럼 메타데이터는 오로지 ALL_TAB_COLUMNS 만 사용하며, ALL_CONSTRAINTS/ALL_CONS_COLUMNS 는 조회하지 않는다.
 * - 수급->중계(S2R): 접속한 스키마의 ALL_TAB_COLUMNS 만 조회한다 (findColumns).
 * - 중계->수급(R2S): 접속한 스키마의 ALL_TAB_COLUMNS 와 DB Link 너머의 ALL_TAB_COLUMNS@{dbLink} 를
 *   UNION 하여 조회한다 (findColumnsForRelayToSource).
 */
@Repository
public class ColumnMetaRepository {

    private final NamedParameterJdbcTemplate sourceNamedJdbcTemplate;
    private final RelayAppProperties props;

    private static final RowMapper<ColumnMeta> ROW_MAPPER = (rs, rowNum) -> {
        ColumnMeta cm = new ColumnMeta();
        cm.setOwner(rs.getString("OWNER"));
        cm.setTableName(rs.getString("TABLE_NAME"));
        cm.setColumnName(rs.getString("COLUMN_NAME"));
        cm.setDataType(rs.getString("DATA_TYPE"));
        cm.setDataLength(toNullableInteger(rs, "DATA_LENGTH"));
        cm.setDataPrecision(toNullableInteger(rs, "DATA_PRECISION"));
        cm.setDataScale(toNullableInteger(rs, "DATA_SCALE"));
        cm.setNullable(rs.getString("NULLABLE"));
        cm.setColumnId(rs.getInt("COLUMN_ID"));
        return cm;
    };

    /**
     * Tibero/Oracle 계열 드라이버는 NUMBER 컬럼을 rs.getObject() 로 조회하면 BigDecimal 로 반환하는 경우가
     * 대부분이라, (Integer) 로 직접 캐스팅하면 ClassCastException 이 발생한다.
     * rs.getInt() + wasNull() 조합으로 안전하게 변환한다.
     */
    private static Integer toNullableInteger(java.sql.ResultSet rs, String columnLabel) throws java.sql.SQLException {
        int value = rs.getInt(columnLabel);
        return rs.wasNull() ? null : value;
    }

    public ColumnMetaRepository(@Qualifier("sourceNamedJdbcTemplate") NamedParameterJdbcTemplate sourceNamedJdbcTemplate,
                                 RelayAppProperties props) {
        this.sourceNamedJdbcTemplate = sourceNamedJdbcTemplate;
        this.props = props;
    }

    /**
     * 지정한 테이블의 전체 컬럼 목록을 COLUMN_ID(정의 순서) 순으로 조회한다.
     * 수급->중계(S2R): 접속한 스키마의 ALL_TAB_COLUMNS 만 조회한다.
     */
    public List<ColumnMeta> findColumns(String tableName) {
        String sql = "SELECT OWNER, TABLE_NAME, COLUMN_NAME, DATA_TYPE, DATA_LENGTH, "
                + "DATA_PRECISION, DATA_SCALE, NULLABLE, COLUMN_ID "
                + "FROM ALL_TAB_COLUMNS "
                + "WHERE OWNER IN (:owners) "
                + "AND TABLE_NAME = :tableName "
                + "ORDER BY COLUMN_ID";

        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("owners", props.getSourceOwners())
                .addValue("tableName", tableName);

        return sourceNamedJdbcTemplate.query(sql, params, ROW_MAPPER);
    }

    /**
     * 중계->수급(R2S) 전용 컬럼 조회.
     * 접속한 스키마의 ALL_TAB_COLUMNS(OWNER: relay-app.source-owners) 와,
     * DB Link(relay-app.metadata-db-link, 예: DL_DW) 너머의 ALL_TAB_COLUMNS@{dbLink}
     * (OWNER: relay-app.metadata-db-link-owners, 예: PETDWH) 를 UNION 하여 조회한다.
     */
    public List<ColumnMeta> findColumnsForRelayToSource(String tableName) {
        String dbLink = props.getMetadataDbLink();
        String sql = "SELECT OWNER, TABLE_NAME, COLUMN_NAME, DATA_TYPE, DATA_LENGTH, "
                + "DATA_PRECISION, DATA_SCALE, NULLABLE, COLUMN_ID "
                + "FROM ALL_TAB_COLUMNS "
                + "WHERE OWNER IN (:owners) "
                + "AND TABLE_NAME = :tableName "
                + "UNION "
                + "SELECT OWNER, TABLE_NAME, COLUMN_NAME, DATA_TYPE, DATA_LENGTH, "
                + "DATA_PRECISION, DATA_SCALE, NULLABLE, COLUMN_ID "
                + "FROM ALL_TAB_COLUMNS@" + dbLink + " "
                + "WHERE OWNER IN (:dbLinkOwners) "
                + "AND TABLE_NAME = :tableName "
                + "ORDER BY COLUMN_ID";

        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("owners", props.getSourceOwners())
                .addValue("dbLinkOwners", props.getMetadataDbLinkOwners())
                .addValue("tableName", tableName);

        return sourceNamedJdbcTemplate.query(sql, params, ROW_MAPPER);
    }
}

