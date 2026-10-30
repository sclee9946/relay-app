package com.relay.service;

import com.relay.config.RelayAppProperties;
import com.relay.domain.IfEventRow;
import com.relay.domain.IfTableMng;
import com.relay.domain.LinkType;
import com.relay.domain.TableHist;
import com.relay.repository.relay.RelayIfTableRepository;
import com.relay.repository.source.IfTableMngRepository;
import com.relay.repository.source.SourceIfEventRepository;
import com.relay.repository.source.TableHistRepository;
import com.relay.util.DateRange;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * 수급 -> 중계 배치 (요구사항 3-1).
 * 대상 테이블은 TB_IF_TABLE_MNG 에서 USE_YN='Y' AND LINK='S2R' 인 행만 조회한다.
 *
 * 테이블/컬럼 모두 동적으로 처리하며(핵심1, 핵심2), 테이블 단위로 독립적으로 처리한다(핵심5, 요구사항 15).
 *
 * [대용량 처리] 하루 수백만 건이 쌓이는 테이블도 처리할 수 있도록, 테이블 전체를 메모리에 올리지 않고
 * relay-app.chunk-size 건씩 "읽기 -> 중계 INSERT/COMMIT -> 수급 SUCCESS_YN 갱신/COMMIT" 을 반복한다.
 * 조회는 "IF_SEQ > 마지막으로 처리한 IF_SEQ" 키셋 방식이라 IF_SEQ ASC 순서는 청크 간에도 그대로 유지된다(요구사항 13).
 *
 * 청크 하나의 처리 순서는 XA 를 쓰지 않는 기존 규칙과 동일하다 (요구사항 16):
 *   1) Tibero IF 조회 (청크)
 *   2) MariaDB INSERT (JDBC 배치) + COMMIT
 *   3) Tibero SUCCESS_YN = 'Y' 갱신 + COMMIT
 * 2~3 사이 장애가 나더라도 중계 DB 의 IF_SEQ PK 로 중복 적재는 방지되고(ON DUPLICATE KEY UPDATE),
 * 수급 SUCCESS_YN 이 'N' 으로 남아 재처리 시 해당 청크부터 다시 이어서 처리된다.
 *
 * [트랜잭션 범위 주의] 커밋 단위가 "연계 테이블 1개" 에서 "청크 1개" 로 바뀌었다.
 * 테이블 처리 도중 실패하면, 그 이전 청크는 이미 커밋(중계 적재 + 수급 SUCCESS_YN='Y')된 상태로 남고
 * 실패한 청크만 롤백된다. 남은 데이터는 SUCCESS_YN='N' 이므로 재처리(retry)로 이어서 처리한다.
 * 다른 테이블의 처리 결과에는 영향을 주지 않는다 (요구사항 15, 22).
 */
@Service
public class SourceToRelayService {

    private static final Logger log = LoggerFactory.getLogger(SourceToRelayService.class);

    /** IF_SEQ 시퀀스는 1 이상이므로, 첫 청크 조회에서는 모든 이벤트가 대상이 되도록 -1 에서 시작한다. */
    private static final long INITIAL_LAST_IF_SEQ = -1L;

    /** 진행 상황 로그를 남길 청크 간격 (너무 잦은 로그 방지) */
    private static final int PROGRESS_LOG_EVERY_CHUNKS = 20;

    private final IfTableMngRepository ifTableMngRepository;
    private final ColumnMetadataService columnMetadataService;
    private final DynamicSqlBuilder sqlBuilder;
    private final RelayAppProperties props;
    private final SourceIfEventRepository sourceIfEventRepository;
    private final RelayIfTableRepository relayIfTableRepository;
    private final TableHistRepository tableHistRepository;
    private final NotificationService notificationService;
    private final TransactionTemplate relayTx;
    private final TransactionTemplate sourceTx;

    public SourceToRelayService(IfTableMngRepository ifTableMngRepository,
                                 ColumnMetadataService columnMetadataService,
                                 DynamicSqlBuilder sqlBuilder,
                                 RelayAppProperties props,
                                 SourceIfEventRepository sourceIfEventRepository,
                                 RelayIfTableRepository relayIfTableRepository,
                                 TableHistRepository tableHistRepository,
                                 NotificationService notificationService,
                                 @Qualifier("relayTransactionManager") PlatformTransactionManager relayTxManager,
                                 @Qualifier("sourceTransactionManager") PlatformTransactionManager sourceTxManager) {
        this.ifTableMngRepository = ifTableMngRepository;
        this.columnMetadataService = columnMetadataService;
        this.sqlBuilder = sqlBuilder;
        this.props = props;
        this.sourceIfEventRepository = sourceIfEventRepository;
        this.relayIfTableRepository = relayIfTableRepository;
        this.tableHistRepository = tableHistRepository;
        this.notificationService = notificationService;
        this.relayTx = new TransactionTemplate(relayTxManager);
        this.sourceTx = new TransactionTemplate(sourceTxManager);
    }

    /** @return 처리 대상 테이블 중 실패 없이 완료된 테이블 수 */
    public int run(String batchId) {
        List<IfTableMng> targets = ifTableMngRepository.findUsableTargets(LinkType.S2R);
        DateRange range = DateRange.yesterdayToToday(LocalDate.now());
        Timestamp startDt = Timestamp.valueOf(range.getStartDt());
        Timestamp endDt = Timestamp.valueOf(range.getEndDt());

        int successCount = 0;
        for (IfTableMng target : targets) {
            LocalDateTime tableStart = LocalDateTime.now();
            AtomicInteger progress = new AtomicInteger();
            try {
                int processed = processOneTable(target, startDt, endDt, progress);
                tableHistRepository.insert(success(batchId, target.getIfTableNm(), tableStart, processed));
                successCount++;
            } catch (Exception e) {
                log.error("수급->중계 처리 실패. table={}, 실패 전까지 커밋된 건수={}", target.getIfTableNm(), progress.get(), e);
                tableHistRepository.insert(fail(batchId, target.getIfTableNm(), tableStart, progress.get(), e.getMessage()));
                notificationService.notifyFailure(batchId, target.getIfTableNm(), "SOURCE_TO_RELAY_FAIL", e.getMessage());
                // 실패해도 다음 테이블 계속 처리 (요구사항 22)
            }
        }
        return successCount;
    }

    /**
     * 재처리 CLI(RetryService) 전용 진입점. 특정 테이블 하나만, 지정한 날짜 범위 기준으로 재처리한다.
     * 일반 배치(run)와 동일한 처리 로직(processOneTable)을 재사용하되, 이력/알림도 동일하게 남긴다.
     */
    public int runForTable(String batchId, IfTableMng target, Timestamp startDt, Timestamp endDt) {
        LocalDateTime start = LocalDateTime.now();
        AtomicInteger progress = new AtomicInteger();
        try {
            int processed = processOneTable(target, startDt, endDt, progress);
            tableHistRepository.insert(success(batchId, target.getIfTableNm(), start, processed));
            return processed;
        } catch (Exception e) {
            log.error("수급->중계 재처리 실패. table={}, 실패 전까지 커밋된 건수={}", target.getIfTableNm(), progress.get(), e);
            tableHistRepository.insert(fail(batchId, target.getIfTableNm(), start, progress.get(), e.getMessage()));
            notificationService.notifyFailure(batchId, target.getIfTableNm(), "RETRY_SOURCE_TO_RELAY_FAIL", e.getMessage());
            throw e;
        }
    }

    /**
     * @param progress 청크가 커밋될 때마다 누적 처리 건수를 갱신한다. 실패 시 "어디까지 커밋됐는지" 를 이력에 남기기 위함.
     * @return 이번 실행에서 중계로 적재(커밋)한 총 건수
     */
    private int processOneTable(IfTableMng target, Timestamp startDt, Timestamp endDt, AtomicInteger progress) {
        String ifTableNm = target.getIfTableNm();
        List<String> businessColumns = columnMetadataService.getBusinessColumns(ifTableNm);
        int chunkSize = props.getChunkSize();

        String selectSql = sqlBuilder.buildIfEventChunkSelect(ifTableNm, businessColumns);
        String insertSql = sqlBuilder.buildRelayInsert(ifTableNm, businessColumns);
        String updateSql = sqlBuilder.buildSourceSuccessYnUpdate(ifTableNm);

        long lastIfSeq = INITIAL_LAST_IF_SEQ;
        int total = 0;
        int chunkNo = 0;

        while (true) {
            // 1) Tibero IF 조회 (전날 00:00 ~ 금일 00:00, SUCCESS_YN='N', IF_SEQ ASC, 청크 크기만큼만)
            List<IfEventRow> chunk = sourceIfEventRepository.findChunk(selectSql, startDt, endDt, lastIfSeq, chunkSize);
            if (chunk.isEmpty()) {
                break;
            }

            List<Long> chunkSeqs = new ArrayList<>(chunk.size());
            for (IfEventRow row : chunk) {
                chunkSeqs.add(row.getIfSeq());
            }

            // 2~3) MariaDB INSERT (JDBC 배치, IF_SEQ ASC 순서 그대로, 스킵/병합 없음) + COMMIT
            relayTx.executeWithoutResult(status -> relayIfTableRepository.insertBatch(insertSql, businessColumns, chunk));

            // 4) 중계 커밋이 끝난 청크만 Tibero SUCCESS_YN 갱신 + COMMIT
            sourceTx.executeWithoutResult(status -> sourceIfEventRepository.markSuccessBatch(updateSql, chunkSeqs));

            lastIfSeq = chunkSeqs.get(chunkSeqs.size() - 1);
            total += chunk.size();
            progress.set(total);
            chunkNo++;

            if (chunkNo % PROGRESS_LOG_EVERY_CHUNKS == 0) {
                log.info("수급->중계 진행 중. table={}, 누적 처리={}건, 마지막 IF_SEQ={}", ifTableNm, total, lastIfSeq);
            }

            // 청크가 꽉 차지 않았다면 더 이상 남은 데이터가 없다.
            if (chunk.size() < chunkSize) {
                break;
            }
        }

        return total;
    }

    private TableHist success(String batchId, String tableNm, LocalDateTime start, int cnt) {
        TableHist h = new TableHist(batchId, tableNm, start);
        h.setEndDt(LocalDateTime.now());
        h.setProcessCnt(cnt);
        h.setResultCd("SUCCESS");
        return h;
    }

    /** @param committedCnt 실패하기 전까지 이미 커밋된 건수 (청크 단위 커밋이므로 0 이 아닐 수 있다) */
    private TableHist fail(String batchId, String tableNm, LocalDateTime start, int committedCnt, String msg) {
        TableHist h = new TableHist(batchId, tableNm, start);
        h.setEndDt(LocalDateTime.now());
        h.setProcessCnt(committedCnt);
        h.setResultCd("FAIL");
        h.setErrorMsg(msg);
        return h;
    }
}
