package com.relay.repository.source;

import com.relay.config.RelayAppProperties;
import com.relay.domain.BatchHist;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;

@Repository
public class BatchHistRepository {

    private final JdbcTemplate sourceJdbcTemplate;
    private final String tableName;

    public BatchHistRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate,
                                RelayAppProperties props) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
        this.tableName = props.getHistory().getBatchHistTable();
    }

    public void insertStart(BatchHist hist) {
        String sql = "INSERT INTO " + tableName + " (BATCH_ID, BATCH_TYPE, START_DT, REG_DT) VALUES (?, ?, ?, ?)";
        sourceJdbcTemplate.update(sql,
                hist.getBatchId(), hist.getBatchType(), Timestamp.valueOf(hist.getStartDt()), Timestamp.valueOf(java.time.LocalDateTime.now()));
    }

    public void updateResult(String batchId, java.time.LocalDateTime endDt, String resultCd) {
        String sql = "UPDATE " + tableName + " SET END_DT = ?, RESULT_CD = ? WHERE BATCH_ID = ?";
        sourceJdbcTemplate.update(sql, Timestamp.valueOf(endDt), resultCd, batchId);
    }
}
