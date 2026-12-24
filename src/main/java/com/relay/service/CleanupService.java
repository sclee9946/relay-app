package com.relay.service;

import com.relay.config.RelayAppProperties;
import com.relay.domain.IfTableMng;
import com.relay.domain.LinkType;
import com.relay.domain.TableHist;
import com.relay.exception.RelayException;
import com.relay.repository.relay.RelayIfTableRepository;
import com.relay.repository.source.IfTableMngRepository;
import com.relay.repository.source.TableHistRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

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

    /** 정기 배치(오전 8시): LINK='S2R' 전체 테이블 정리. @return 실패 없이 완료된 테이블 수 */
    public int run(String batchId) {
        List<IfTableMng> targets = ifTableMngRepository.findTargetsByLink(LinkType.S2R);
        return targets.size() - cleanup(batchId, targets);
    }

    /**
     * 수동 실행(CLI)용: 특정 테이블 하나 또는 "ALL"(LINK='S2R' 전체)을 정리한다.
     * @param tableName 원본 업무 테이블명 또는 IF 테이블명, 혹은 "ALL"
     * @return 실패한 테이블 수
     */
    public int runManual(String batchId, String tableName) {
        List<IfTableMng> all = ifTableMngRepository.findTargetsByLink(LinkType.S2R);
        String name = tableName.trim();
        List<IfTableMng> targets;
        if ("ALL".equalsIgnoreCase(name)) {
            targets = all;
        } else {
            targets = new ArrayList<>();
            for (IfTableMng t : all) {
                if (name.equalsIgnoreCase(t.getIfTableNm()) || name.equalsIgnoreCase(t.getSourceTableNm())) {
                    targets.add(t);
                }
            }
            if (targets.isEmpty()) {
                throw new RelayException("CLEANUP_TARGET_NOT_FOUND",
                        "정리 대상 테이블을 찾을 수 없습니다 (TB_IF_TABLE_MNG 에 LINK='S2R' 로 등록되어 있어야 합니다): " + tableName);
            }
        }
        return cleanup(batchId, targets);
    }

    /** @return 실패한 테이블 수 (실패해도 다음 테이블을 계속 처리한다) */
    private int cleanup(String batchId, List<IfTableMng> targets) {
        LocalDate cutoff = LocalDate.now().minusDays(props.getIfDataRetentionDays());
        Timestamp cutoffTs = Timestamp.valueOf(cutoff.atStartOfDay());
        int chunkSize = props.getCleanupChunkSize();
        log.info("중계 연계 테이블 정리 시작. batchId={}, 대상 테이블 수={}, 보관 기준일(이전 삭제)={}, chunkSize={}",
                batchId, targets.size(), cutoff, chunkSize);

        int failedCount = 0;
        for (IfTableMng target : targets) {
            LocalDateTime start = LocalDateTime.now();
            try {
                int deleted = deleteOldDataInChunks(target.getIfTableNm(), cutoffTs, chunkSize);
                log.info("중계 연계 테이블 정리 완료. table={}, 삭제={}건", target.getIfTableNm(), deleted);
                tableHistRepository.insert(hist(batchId, target.getIfTableNm(), start, deleted, "SUCCESS", null));
            } catch (Exception e) {
                failedCount++;
                log.error("중계 연계 테이블 정리 실패. table={}", target.getIfTableNm(), e);
                tableHistRepository.insert(hist(batchId, target.getIfTableNm(), start, 0, "FAIL", e.getMessage()));
                notificationService.notifyFailure(batchId, target.getIfTableNm(), "CLEANUP_FAIL", e.getMessage());
            }
        }
        return failedCount;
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
