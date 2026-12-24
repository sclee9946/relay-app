package com.relay.scheduler;

import com.relay.domain.BatchHist;
import com.relay.repository.source.BatchHistRepository;
import com.relay.service.CleanupService;
import com.relay.service.NotificationService;
import com.relay.service.RelayToSourceService;
import com.relay.service.SourceToRelayService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * 3개의 정기 배치를 cron 설정에 따라 실행한다.
 * cron 표현식은 코드에 하드코딩하지 않고 application.yml (batch.schedule.*) 에서 주입받는다 (요구사항 4).
 * "${...}" 플레이스홀더는 Spring 이 기동 시점에 해석하므로, 실행 시간 변경은 설정 파일 수정만으로 가능하다
 * (반영을 위해서는 재기동이 필요하며, 코드 재빌드/재배포는 불필요하다).
 */
@Component
public class BatchScheduler {

    private static final Logger log = LoggerFactory.getLogger(BatchScheduler.class);

    private final SourceToRelayService sourceToRelayService;
    private final RelayToSourceService relayToSourceService;
    private final CleanupService cleanupService;
    private final BatchHistRepository batchHistRepository;
    private final NotificationService notificationService;

    public BatchScheduler(SourceToRelayService sourceToRelayService,
                           RelayToSourceService relayToSourceService,
                           CleanupService cleanupService,
                           BatchHistRepository batchHistRepository,
                           NotificationService notificationService) {
        this.sourceToRelayService = sourceToRelayService;
        this.relayToSourceService = relayToSourceService;
        this.cleanupService = cleanupService;
        this.batchHistRepository = batchHistRepository;
        this.notificationService = notificationService;
    }

    /** 수급 -> 중계 (기본: 새벽 1시) */
    @Scheduled(cron = "${batch.schedule.source-to-relay}", zone = "${batch.zone}")
    public void runSourceToRelay() {
        runWithHistory("SOURCE_TO_RELAY", sourceToRelayService::run);
    }

    /** 중계 -> 수급 (기본: 새벽 4시) */
    @Scheduled(cron = "${batch.schedule.relay-to-source}", zone = "${batch.zone}")
    public void runRelayToSource() {
        runWithHistory("RELAY_TO_SOURCE", relayToSourceService::run);
    }

    /** 중계 DB 연계 테이블 정리 (기본: 오전 8시) */
    @Scheduled(cron = "${batch.schedule.cleanup-if-data}", zone = "${batch.zone}")
    public void runCleanup() {
        runWithHistory("CLEANUP_IF_DATA", cleanupService::run);
    }

    private void runWithHistory(String batchType, java.util.function.Function<String, Integer> task) {
        String batchId = batchType + "-" + UUID.randomUUID();
        LocalDateTime start = LocalDateTime.now();
        batchHistRepository.insertStart(new BatchHist(batchId, batchType, start));
        log.info("배치 시작. type={}, batchId={}", batchType, batchId);

        String resultCd = "SUCCESS";
        try {
            int successTables = task.apply(batchId);
            log.info("배치 완료. type={}, batchId={}, successTables={}", batchType, batchId, successTables);
        } catch (Exception e) {
            // 개별 테이블 실패는 각 Service 내부에서 잡아 계속 진행하므로,
            // 여기까지 예외가 올라오는 것은 배치 자체의 치명적 오류(설정 오류 등)를 의미한다.
            resultCd = "FAIL";
            log.error("배치 실행 중 치명적 오류 발생. type={}, batchId={}", batchType, batchId, e);
            // 테이블 단위가 아닌 배치 자체의 실패도 에러 로그 + 문자 알림을 남긴다. (테이블명은 "ALL" 로 기록)
            notificationService.notifyFailure(batchId, "ALL", batchType + "_FAIL", e.getMessage());
        } finally {
            batchHistRepository.updateResult(batchId, LocalDateTime.now(), resultCd);
        }
    }
}
