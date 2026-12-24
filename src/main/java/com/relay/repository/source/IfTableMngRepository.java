package com.relay.repository.source;

import com.relay.config.RelayAppProperties;
import com.relay.domain.IfTableMng;
import com.relay.domain.LinkType;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * TB_IF_TABLE_MNG 조회.
 * 연계 대상 테이블 추가/삭제 시 재빌드/재배포가 필요 없어야 하므로 (요구사항 5)
 * 테이블명을 Java 코드에 절대 하드코딩하지 않고 application.yml 의 relay-app.if-table-mng-name 값만 사용한다.
 *
 * LINK 컬럼(S2R / R2S)으로 연계 방향을 구분하며, 각 배치는 자신의 방향에 해당하는 행만 조회한다.
 */
@Repository
public class IfTableMngRepository {

    private static final String SELECT_COLUMNS = "TABLE_ID, SOURCE_TABLE_NM, IF_TABLE_NM, USE_YN, LINK ";

    private final JdbcTemplate sourceJdbcTemplate;
    private final RelayAppProperties props;

    private static final RowMapper<IfTableMng> ROW_MAPPER = (rs, rowNum) -> new IfTableMng(
            rs.getLong("TABLE_ID"),
            rs.getString("SOURCE_TABLE_NM"),
            rs.getString("IF_TABLE_NM"),
            rs.getString("USE_YN"),
            rs.getString("LINK")
    );

    public IfTableMngRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate,
                                 RelayAppProperties props) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
        this.props = props;
    }

    /** USE_YN = 'Y' 이면서 지정한 연계 방향(LINK)인 대상 테이블 조회 */
    public List<IfTableMng> findUsableTargets(LinkType link) {
        String sql = "SELECT " + SELECT_COLUMNS
                + "FROM " + props.getIfTableMngName() + " "
                + "WHERE USE_YN = 'Y' "
                + "AND LINK = ? "
                + "ORDER BY TABLE_ID ASC";
        return sourceJdbcTemplate.query(sql, ROW_MAPPER, link.name());
    }

    /**
     * USE_YN 과 무관하게 지정한 연계 방향(LINK)으로 등록된 테이블 전체를 조회한다.
     * 중계 DB 연계 테이블 정리 배치(오전 8시)는 현재 사용 중단된(USE_YN='N') 테이블에 남아있는 과거 데이터도
     * 정리 대상이므로 이 메서드를 사용한다.
     */
    public List<IfTableMng> findTargetsByLink(LinkType link) {
        String sql = "SELECT " + SELECT_COLUMNS
                + "FROM " + props.getIfTableMngName() + " "
                + "WHERE LINK = ? "
                + "ORDER BY TABLE_ID ASC";
        return sourceJdbcTemplate.query(sql, ROW_MAPPER, link.name());
    }

    /**
     * 재처리 CLI 는 사용자가 원본 업무 테이블명 또는 IF 테이블명 어느 쪽으로 입력해도
     * 대상을 찾을 수 있도록 둘 다 조회하되, 지정한 연계 방향(LINK)의 행만 대상으로 한다.
     */
    public Optional<IfTableMng> findByAnyTableName(String tableName, LinkType link) {
        String sql = "SELECT " + SELECT_COLUMNS
                + "FROM " + props.getIfTableMngName() + " "
                + "WHERE (UPPER(SOURCE_TABLE_NM) = UPPER(?) OR UPPER(IF_TABLE_NM) = UPPER(?)) "
                + "AND LINK = ?";
        List<IfTableMng> result = sourceJdbcTemplate.query(sql, ROW_MAPPER, tableName, tableName, link.name());
        return result.stream().findFirst();
    }
}
