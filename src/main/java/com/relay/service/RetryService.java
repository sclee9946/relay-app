package com.relay.service;

import com.relay.domain.BatchHist;
import com.relay.domain.IfTableMng;
import com.relay.domain.LinkType;
import com.relay.exception.RelayException;
import com.relay.repository.source.BatchHistRepository;
import com.relay.repository.source.IfTableMngRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

/**
 * 실패 데이터 재처리 서비스 (요구사항 24).
 * 자동 재처리는 하지 않으며, 관리자가 CLI 를 통해 명시적으로 호출한다.
 *
 * 수급->중계(S2R), 중계->수급(R2S) 은 서로 독립적인 배치이므로 관리자가 지정한 방향 하나만 재실행한다.
 * 대상은 특정 테이블 하나 또는 "ALL"(해당 방향의 USE_YN='Y' 인 전체 테이블) 이다.
 *
 * - S2R: 지정한 날짜(targetDate) 하루치(00:00 ~ 익일 00:00) 의 SUCCESS_YN='N' 이벤트를 재처리한다.
 * - R2S: 중계->수급은 OCCRNC_DT 와 무관하게 SUCCESS_YN='N' 전체를 처리하므로 targetDate 는 사용되지 않는다.
 *
 * 테이블별 처리 이력/에러 로그/문자 알림은 각 연계 Service(runForTable) 안에서 남긴다.
 */
@Service
public class RetryService {

    private static final Logger log = LoggerFactory.getLogger(RetryService.class);
    private static final DateTimeFormatter TARGET_DATE_FORMAT = DateTimeFormatter.ofPattern("yyyyMMdd");
    private static final String ALL = "ALL";

    private final IfTableMngRepository ifTableMngRepository;
    private final SourceToRelayService sourceToRelayService;
    private final RelayToSourceService relayToSourceService;
    private final BatchHistRepository batchHistRepository;

    public RetryService(IfTableMngRepository ifTableMngRepository,
                         SourceToRelayService sourceToRelayService,
                         RelayToSourceService relayToSourceService,
                         BatchHistRepository batchHistRepository) {
        this.ifTableMngRepository = ifTableMngRepository;
        this.sourceToRelayService = sourceToRelayService;
        this.relayToSourceService = relayToSourceService;
        this.batchHistRepository = batchHistRepository;
    }

    /**
     * @param targetDate yyyyMMdd 형식의 재처리 대상일 (S2R 에서만 조회 범위로 사용, R2S 는 무시)
     * @param tableName  원본 업무 테이블명 또는 IF 테이블명, 혹은 "ALL"(해당 방향 전체 테이블)
     * @param direction  S2R(수급->중계) 또는 R2S(중계->수급) - 지정한 방향만 재처리한다.
     */
    public void retry(String targetDate, String tableName, String direction) {
        LocalDate date = parseDate(targetDate);
        LinkType link = LinkType.parse(direction);
        List<IfTableMng> targets = resolveTargets(tableName, link);

        String batchId = "RETRY-" + link + "-" + UUID.randomUUID();
        batchHistRepository.insertStart(new BatchHist(batchId, "RETRY_" + link, LocalDateTime.now()));

        log.info("재처리 시작. batchId={}, targetDate={}, table={}, direction={}, 대상 테이블 수={}",
                batchId, targetDate, tableName, link, targets.size());
        if (link == LinkType.R2S) {
            log.info("R2S 재처리는 targetDate 와 무관하게 SUCCESS_YN='N' 인 데이터를 모두 처리합니다.");
        }

        Timestamp startDt = Timestamp.valueOf(date.atStartOfDay());
        Timestamp endDt = Timestamp.valueOf(date.plusDays(1).atStartOfDay());

        int failedCount = 0;
        String resultCd = "FAIL";
        try {
            for (IfTableMng target : targets) {
                try {
                    if (link == LinkType.S2R) {
                        sourceToRelayService.runForTable(batchId, target, startDt, endDt);
                    } else {
                        relayToSourceService.runForTable(batchId, target);
                    }
                } catch (Exception e) {
                    // 테이블 이력 / 에러 로그 / 문자 알림은 runForTable 내부에서 이미 처리됨.
                    // 실패해도 다음 테이블을 계속 재처리한다.
                    failedCount++;
                }
            }
            if (failedCount == 0) {
                resultCd = "SUCCESS";
            }
        } finally {
            batchHistRepository.updateResult(batchId, LocalDateTime.now(), resultCd);
            log.info("재처리 종료. batchId={}, result={}, 실패 테이블 수={}", batchId, resultCd, failedCount);
        }

        if (failedCount > 0) {
            throw new RelayException("RETRY_FAILED",
                    "재처리 실패 테이블 수: " + failedCount + " / " + targets.size() + " (상세는 TB_IF_TABLE_HIST, TB_IF_ERROR_HIST 참고)");
        }
    }

    private List<IfTableMng> resolveTargets(String tableName, LinkType link) {
        String name = tableName.trim();
        if (ALL.equalsIgnoreCase(name)) {
            return ifTableMngRepository.findUsableTargets(link);
        }
        IfTableMng target = ifTableMngRepository.findByAnyTableName(name, link)
                .orElseThrow(() -> new RelayException("RETRY_TARGET_NOT_FOUND",
                        "TB_IF_TABLE_MNG 에서 대상 테이블을 찾을 수 없습니다. table=" + name + ", LINK=" + link));
        return Collections.singletonList(target);
    }

    private LocalDate parseDate(String targetDate) {
        try {
            return LocalDate.parse(targetDate, TARGET_DATE_FORMAT);
        } catch (Exception e) {
            throw new RelayException("INVALID_DATE_FORMAT", "날짜 형식은 YYYYMMDD 여야 합니다: " + targetDate, e);
        }
    }
}
