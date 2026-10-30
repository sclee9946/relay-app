package com.relay.service;

import com.relay.config.RelayAppProperties;
import com.relay.domain.IfTableMng;
import com.relay.domain.TableHist;
import com.relay.repository.source.IfTableMngRepository;
import com.relay.repository.source.TableHistRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 05:00 IF 데이터 정리 배치 (요구사항 3-3, 26).
 * OCCRNC_DT 기준 보관기간(기본 1년)이 지난 데이터를 삭제한다.
 * 대량 삭제로 인한 Tibero 부하를 줄이기 위해 chunk 단위 Batch Delete 를 반복 수행한다.
 */
@Service
public class CleanupService {

    private static final Logger log = LoggerFactory.getLogger(CleanupService.class);

    private final IfTableMngRepository ifTableMngRepository;
    private final JdbcTemplate sourceJdbcTemplate;
    private final TableHistRepository tableHistRepository;
    private final NotificationService notificationService;
    private final RelayAppProperties props;

    public CleanupService(IfTableMngRepository ifTableMngRepository,
                           @Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate,
                           TableHistRepository tableHistRepository,
                           NotificationService notificationService,
                           RelayAppProperties props) {
        this.ifTableMngRepository = ifTableMngRepository;
        this.sourceJdbcTemplate = sourceJdbcTemplate;
        this.tableHistRepository = tableHistRepository;
        this.notificationService = notificationService;
        this.props = props;
    }

    public int run(String batchId) {
        LocalDate cutoff = LocalDate.now().minusDays(props.getIfDataRetentionDays());
        Timestamp cutoffTs = Timestamp.valueOf(cutoff.atStartOfDay());
        int chunkSize = props.getCleanupChunkSize();

        int successCount = 0;
        for (IfTableMng target : ifTableMngRepository.findAllTargets()) {
            LocalDateTime start = LocalDateTime.now();
            try {
                int deleted = deleteOldDataInChunks(target.getIfTableNm(), cutoffTs, chunkSize);
                tableHistRepository.insert(hist(batchId, target.getIfTableNm(), start, deleted, "SUCCESS", null));
                successCount++;
            } catch (Exception e) {
                log.error("IF 데이터 정리 실패. table={}", target.getIfTableNm(), e);
                tableHistRepository.insert(hist(batchId, target.getIfTableNm(), start, 0, "FAIL", e.getMessage()));
                notificationService.notifyFailure(batchId, target.getIfTableNm(), "CLEANUP_FAIL", e.getMessage());
            }
        }
        return successCount;
    }

    /**
     * Tibero 는 대량 DELETE 시 UNDO/락 부하가 크므로, 한 번에 지우지 않고
     * chunkSize 건씩 반복 삭제한다. (요구사항 26)
     * ROWNUM 을 이용해 삭제 대상을 chunk 단위로 제한한다.
     */
    private int deleteOldDataInChunks(String ifTableName, Timestamp cutoffTs, int chunkSize) {
        String sql = "DELETE FROM " + ifTableName + " "
                + "WHERE IF_SEQ IN ("
                + "  SELECT IF_SEQ FROM ("
                + "    SELECT IF_SEQ FROM " + ifTableName + " WHERE OCCRNC_DT < ?"
                + "  ) WHERE ROWNUM <= ?"
                + ")";

        int totalDeleted = 0;
        while (true) {
            int deleted = sourceJdbcTemplate.update(sql, cutoffTs, chunkSize);
            totalDeleted += deleted;
            if (deleted < chunkSize) {
                break; // 더 이상 삭제할 데이터가 없음
            }
        }
        return totalDeleted;
    }

    private TableHist hist(String batchId, String tableNm, LocalDateTime start, int cnt, String resultCd, String errMsg) {
        TableHist h = new TableHist(batchId, tableNm, start);
        h.setEndDt(LocalDateTime.now());
        h.setProcessCnt(cnt);
        h.setResultCd(resultCd);
        h.setErrorMsg(errMsg);
        return h;
    }
}
