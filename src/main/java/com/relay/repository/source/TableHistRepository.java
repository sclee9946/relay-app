package com.relay.repository.source;

import com.relay.config.RelayAppProperties;
import com.relay.domain.TableHist;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.LocalDateTime;

@Repository
public class TableHistRepository {

    private final JdbcTemplate sourceJdbcTemplate;
    private final String tableName;
    private final String sequenceName;

    public TableHistRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate,
                                RelayAppProperties props) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
        this.tableName = props.getHistory().getTableHistTable();
        // sql/history_tables_ddl.sql 의 시퀀스 명명 규칙(테이블명 + _SEQ)과 일치
        this.sequenceName = tableName + "_SEQ";
    }

    public void insert(TableHist hist) {
        // HIST_SEQ 는 NOT NULL PK 이므로 트리거에 의존하지 않고 시퀀스를 직접 채번해서 명시적으로 넣는다.
        Number seqVal = sourceJdbcTemplate.queryForObject(
                "SELECT " + sequenceName + ".NEXTVAL FROM DUAL", Number.class);
        long histSeq = seqVal.longValue();

        String sql = "INSERT INTO " + tableName
                + " (HIST_SEQ, BATCH_ID, TABLE_NM, START_DT, END_DT, PROCESS_CNT, RESULT_CD, ERROR_MSG, REG_DT) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        sourceJdbcTemplate.update(sql,
                histSeq,
                hist.getBatchId(),
                hist.getTableNm(),
                Timestamp.valueOf(hist.getStartDt()),
                hist.getEndDt() == null ? null : Timestamp.valueOf(hist.getEndDt()),
                hist.getProcessCnt(),
                hist.getResultCd(),
                hist.getErrorMsg(),
                Timestamp.valueOf(LocalDateTime.now()));
    }
}
