package com.relay.service;

import com.relay.config.RelayAppProperties;
import com.relay.domain.IfTableMng;
import com.relay.domain.LinkType;
import com.relay.domain.TableHist;
import com.relay.repository.relay.RelayIfTableRepository;
import com.relay.repository.source.IfTableMngRepository;
import com.relay.repository.source.TableHistRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 오전 8시 중계 DB 연계 테이블 정리 배치 (요구사항 3-3, 26 변경).
 * 수급 DB 의 TB_IF_TABLE_MNG 에서 LINK = 'S2R' 인 테이블(USE_YN 무관)을 조회하여,
 * 중계 DB 의 같은 이름 연계 테이블에서 OCCRNC_DT 가 보관기간(기본 90일)보다 오래된 데이터를 삭제한다.
 * 수급 DB 의 IF 테이블은 건드리지 않는다.
 * 대량 삭제 부하를 줄이기 위해 chunk 단위(DELETE ... LIMIT)로 반복 수행한다.
 */
@Service
public class CleanupService {

    private static final Logger log = LoggerFactory.getLogger(CleanupService.class);

    private final IfTableMngRepository ifTableMngRepository;
    private final RelayIfTableRepository relayIfTableRepository;
    private final TableHistRepository tableHistRepository;
    private final NotificationService notificationService;
    private final RelayAppProperties props;

    public CleanupService(IfTableMngRepository ifTableMngRepository,
                           RelayIfTableRepository relayIfTableRepository,
                           TableHistRepository tableHistRepository,
                           NotificationService notificationService,
                           RelayAppProperties props) {
        this.ifTableMngRepository = ifTableMngRepository;
        this.relayIfTableRepository = relayIfTableRepository;
        this.tableHistRepository = tableHistRepository;
        this.notificationService = notificationService;
        this.props = props;
    }

    public int run(String batchId) {
        LocalDate cutoff = LocalDate.now().minusDays(props.getIfDataRetentionDays());
        Timestamp cutoffTs = Timestamp.valueOf(cutoff.atStartOfDay());
        int chunkSize = props.getCleanupChunkSize();

        int successCount = 0;
        for (IfTableMng target : ifTableMngRepository.findTargetsByLink(LinkType.S2R)) {
            LocalDateTime start = LocalDateTime.now();
            try {
                int deleted = deleteOldDataInChunks(target.getIfTableNm(), cutoffTs, chunkSize);
                tableHistRepository.insert(hist(batchId, target.getIfTableNm(), start, deleted, "SUCCESS", null));
                successCount++;
            } catch (Exception e) {
                log.error("중계 연계 테이블 정리 실패. table={}", target.getIfTableNm(), e);
                tableHistRepository.insert(hist(batchId, target.getIfTableNm(), start, 0, "FAIL", e.getMessage()));
                notificationService.notifyFailure(batchId, target.getIfTableNm(), "CLEANUP_FAIL", e.getMessage());
            }
        }
        return successCount;
    }

    /**
     * 대량 DELETE 시 락/undo 부하가 크므로, 한 번에 지우지 않고 chunkSize 건씩 반복 삭제한다. (요구사항 26)
     */
    private int deleteOldDataInChunks(String ifTableName, Timestamp cutoffTs, int chunkSize) {
        int totalDeleted = 0;
        while (true) {
            int deleted = relayIfTableRepository.deleteOlderThan(ifTableName, cutoffTs, chunkSize);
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
