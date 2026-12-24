package com.relay.cli;

import com.relay.domain.BatchHist;
import com.relay.repository.source.BatchHistRepository;
import com.relay.service.CleanupService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * 중계 DB 연계 테이블 정리 수동 실행 CLI.
 *
 * 사용법:
 *   java -jar relay.jar cleanup [TABLE_NAME|ALL]     (인자를 생략하면 ALL)
 *
 * 예)
 *   java -jar relay.jar cleanup                -> LINK='S2R' 전체 테이블 정리
 *   java -jar relay.jar cleanup ALL            -> 위와 동일
 *   java -jar relay.jar cleanup IF_MAS_BPLC    -> 해당 테이블만 정리
 *
 * 정기 배치(오전 8시)와 동일한 로직(CleanupService)을 1회 실행한 뒤 프로세스를 종료한다.
 * 보관 기간(relay-app.if-data-retention-days)보다 오래된 OCCRNC_DT 데이터를 중계 DB 에서 삭제한다.
 * "cleanup" 인자가 없으면 아무 것도 하지 않고 배치 데몬(스케줄러) 모드로 계속 기동된다.
 */
@Component
public class CleanupCliRunner implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(CleanupCliRunner.class);
    private static final String CLEANUP_COMMAND = "cleanup";

    private final CleanupService cleanupService;
    private final BatchHistRepository batchHistRepository;

    public CleanupCliRunner(CleanupService cleanupService, BatchHistRepository batchHistRepository) {
        this.cleanupService = cleanupService;
        this.batchHistRepository = batchHistRepository;
    }

    @Override
    public void run(String... args) {
        if (args.length == 0 || !CLEANUP_COMMAND.equalsIgnoreCase(args[0])) {
            return; // 배치 데몬 모드 또는 다른 CLI 명령
        }
        if (args.length > 2) {
            log.error("사용법: java -jar relay.jar cleanup [TABLE_NAME|ALL]");
            System.exit(1);
            return;
        }

        String tableName = args.length == 2 ? args[1] : "ALL";
        String batchId = "CLEANUP_IF_DATA-" + UUID.randomUUID();
        int exitCode = 0;
        String resultCd = "FAIL";
        try {
            batchHistRepository.insertStart(new BatchHist(batchId, "CLEANUP_IF_DATA", LocalDateTime.now()));
            int failed = cleanupService.runManual(batchId, tableName);
            if (failed == 0) {
                resultCd = "SUCCESS";
                log.info("정리가 정상적으로 완료되었습니다. batchId={}, table={}", batchId, tableName);
            } else {
                log.error("정리 중 실패한 테이블이 {}개 있습니다 (상세는 TB_IF_TABLE_HIST, TB_IF_ERROR_HIST 참고). batchId={}", failed, batchId);
                exitCode = 1;
            }
        } catch (Exception e) {
            log.error("정리 중 오류가 발생했습니다. batchId={}, table={}", batchId, tableName, e);
            exitCode = 1;
        } finally {
            try {
                batchHistRepository.updateResult(batchId, LocalDateTime.now(), resultCd);
            } catch (Exception e) {
                log.error("배치 이력 갱신 실패. batchId={}", batchId, e);
            }
            System.exit(exitCode);
        }
    }
}
