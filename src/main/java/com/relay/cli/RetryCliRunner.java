package com.relay.cli;

import com.relay.service.RetryService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

/**
 * 재처리 CLI.
 *
 * 사용법:
 *   java -jar relay.jar retry <YYYYMMDD> <TABLE_NAME|ALL> <S2R|R2S>
 *
 * 예)
 *   java -jar relay.jar retry 20260819 IF_MAS_BPLC S2R   -> 수급->중계, 특정 테이블만 재처리
 *   java -jar relay.jar retry 20260819 ALL S2R           -> 수급->중계, 전체 테이블 재처리
 *   java -jar relay.jar retry 20260819 IF_MAS_BPLC R2S   -> 중계->수급, 특정 테이블만 재처리
 *   java -jar relay.jar retry 20260819 ALL R2S           -> 중계->수급, 전체 테이블 재처리
 *
 * 수급->중계, 중계->수급 은 서로 독립된 배치이므로 재처리도 반드시 방향을 명시해야 하며,
 * 지정하지 않은 반대 방향의 데이터는 건드리지 않는다.
 * (R2S 는 OCCRNC_DT 와 무관하게 SUCCESS_YN='N' 전체를 처리하므로 날짜 인자는 사용되지 않는다.)
 *
 * 관리자 화면이나 REST API 는 구현하지 않으며, 커맨드라인 인자만으로 동작한다 (요구사항 25).
 * "retry" 인자가 없으면 아무 것도 하지 않고 그대로 배치 데몬(스케줄러) 모드로 계속 기동된다.
 * "retry" 인자가 있으면 1회성 재처리 후 프로세스를 종료한다.
 */
@Component
public class RetryCliRunner implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(RetryCliRunner.class);
    private static final String RETRY_COMMAND = "retry";

    private final RetryService retryService;

    public RetryCliRunner(RetryService retryService) {
        this.retryService = retryService;
    }

    @Override
    public void run(String... args) {
        if (args.length == 0 || !RETRY_COMMAND.equalsIgnoreCase(args[0])) {
            return; // 배치 데몬 모드: 스케줄러가 계속 동작
        }

        if (args.length != 4) {
            log.error("사용법: java -jar relay.jar retry <YYYYMMDD> <TABLE_NAME|ALL> <S2R|R2S>");
            log.error("  S2R = 수급->중계 재처리, R2S = 중계->수급 재처리 (둘 중 하나만 실행됨), ALL = 해당 방향 전체 테이블");
            System.exit(1);
            return;
        }

        String targetDate = args[1];
        String tableName = args[2];
        String direction = args[3];
        int exitCode = 0;
        try {
            retryService.retry(targetDate, tableName, direction);
            log.info("재처리가 정상적으로 완료되었습니다. targetDate={}, table={}, direction={}",
                    targetDate, tableName, direction);
        } catch (Exception e) {
            log.error("재처리 중 오류가 발생했습니다. targetDate={}, table={}, direction={}",
                    targetDate, tableName, direction, e);
            exitCode = 1;
        } finally {
            System.exit(exitCode);
        }
    }
}
