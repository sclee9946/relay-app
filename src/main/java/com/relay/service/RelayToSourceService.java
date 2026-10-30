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
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * 중계 -> 수급 배치 (요구사항 3-2).
 *
 * 수급->중계와 마찬가지로 테이블/컬럼 모두 동적으로 처리한다.
 *   - 대상 테이블: TB_IF_TABLE_MNG 에서 USE_YN='Y' AND LINK='R2S' 인 행
 *   - 컬럼 구조  : SOURCE_TABLE_NM(수급 원본 테이블)을 ALL_TAB_COLUMNS 로 조회한 컬럼 목록
 *   - 조회 대상  : 중계 DB 의 IF_TABLE_NM 테이블에서 SUCCESS_YN='N' 인 데이터 (OCCRNC_DT 와 무관), IF_SEQ ASC
 *   - 적재 대상  : 수급 DB 의 IF_TABLE_NM 테이블 (IF_SEQ, 원본컬럼, FLAG, OCCRNC_DT, SUCCESS_YN='N')
 *   - 완료 처리  : 수급 적재가 성공하면 중계 DB 의 SUCCESS_YN 을 'Y' 로 갱신 (삭제는 타 시스템 담당)
 *
 * [대용량 처리] 하루 수백만 건이 쌓이는 테이블도 처리할 수 있도록, 테이블 전체를 메모리에 올리지 않고
 * relay-app.chunk-size 건씩 "읽기 -> 수급 INSERT/COMMIT -> 중계 SUCCESS_YN 갱신/COMMIT" 을 반복한다.
 * 조회는 "IF_SEQ > 마지막으로 처리한 IF_SEQ" 키셋 방식이라 IF_SEQ ASC 순서는 청크 간에도 그대로 유지된다(요구사항 13).
 *
 * 청크 하나의 처리 순서는 XA 를 쓰지 않는 기존 규칙과 동일하다 (요구사항 16):
 *   1) 중계 DB 조회 (read-only, 청크)
 *   2) 수급 DB INSERT (JDBC 배치) + COMMIT
 *   3) 중계 DB SUCCESS_YN = 'Y' 갱신 + COMMIT
 * 2~3 사이 장애가 나더라도 중계 SUCCESS_YN 이 'N' 으로 남으므로 다음 실행 시 다시 조회되며,
 * 수급 IF 테이블에 이미 적재된 IF_SEQ 는 건너뛰므로(findExistingSeqs) 중복 적재되지 않는다.
 *
 * [트랜잭션 범위 주의] 커밋 단위가 "연계 테이블 1개" 에서 "청크 1개" 로 바뀌었다.
 * 테이블 처리 도중 실패하면, 그 이전 청크는 이미 커밋(수급 적재 + 중계 SUCCESS_YN='Y')된 상태로 남고
 * 실패한 청크만 롤백된다. 남은 데이터는 SUCCESS_YN='N' 이므로 다음 실행/재처리(retry)에서 이어서 처리된다.
 * 다른 테이블의 처리 결과에는 영향을 주지 않으며, 이력/에러로그/문자 알림을 남긴 뒤 다음 테이블을 계속 처리한다 (요구사항 15, 22).
 */
@Service
public class RelayToSourceService {

    private static final Logger log = LoggerFactory.getLogger(RelayToSourceService.class);

    /** IF_SEQ 시퀀스는 1 이상이므로, 첫 청크 조회에서는 모든 이벤트가 대상이 되도록 -1 에서 시작한다. */
    private static final long INITIAL_LAST_IF_SEQ = -1L;

    /** 진행 상황 로그를 남길 청크 간격 (너무 잦은 로그 방지) */
    private static final int PROGRESS_LOG_EVERY_CHUNKS = 20;

    private final IfTableMngRepository ifTableMngRepository;
    private final ColumnMetadataService columnMetadataService;
    private final DynamicSqlBuilder sqlBuilder;
    private final RelayAppProperties props;
    private final RelayIfTableRepository relayIfTableRepository;
    private final SourceIfEventRepository sourceIfEventRepository;
    private final TableHistRepository tableHistRepository;
    private final NotificationService notificationService;
    private final TransactionTemplate sourceTx;
    private final TransactionTemplate relayTx;

    public RelayToSourceService(IfTableMngRepository ifTableMngRepository,
                                 ColumnMetadataService columnMetadataService,
                                 DynamicSqlBuilder sqlBuilder,
                                 RelayAppProperties props,
                                 RelayIfTableRepository relayIfTableRepository,
                                 SourceIfEventRepository sourceIfEventRepository,
                                 TableHistRepository tableHistRepository,
                                 NotificationService notificationService,
                                 @Qualifier("sourceTransactionManager") PlatformTransactionManager sourceTxManager,
                                 @Qualifier("relayTransactionManager") PlatformTransactionManager relayTxManager) {
        this.ifTableMngRepository = ifTableMngRepository;
        this.columnMetadataService = columnMetadataService;
        this.sqlBuilder = sqlBuilder;
        this.props = props;
        this.relayIfTableRepository = relayIfTableRepository;
        this.sourceIfEventRepository = sourceIfEventRepository;
        this.tableHistRepository = tableHistRepository;
        this.notificationService = notificationService;
        this.sourceTx = new TransactionTemplate(sourceTxManager);
        this.relayTx = new TransactionTemplate(relayTxManager);
    }

    /** @return 처리 대상 테이블 중 실패 없이 완료된 테이블 수 */
    public int run(String batchId) {
        List<IfTableMng> targets = ifTableMngRepository.findUsableTargets(LinkType.R2S);

        int successCount = 0;
        for (IfTableMng target : targets) {
            LocalDateTime start = LocalDateTime.now();
            AtomicInteger progress = new AtomicInteger();
            try {
                int processed = processOneTable(target, progress);
                tableHistRepository.insert(success(batchId, target.getIfTableNm(), start, processed));
                successCount++;
            } catch (Exception e) {
                log.error("중계->수급 처리 실패. table={}, 실패 전까지 커밋된 건수={}", target.getIfTableNm(), progress.get(), e);
                tableHistRepository.insert(fail(batchId, target.getIfTableNm(), start, progress.get(), e.getMessage()));
                notificationService.notifyFailure(batchId, target.getIfTableNm(), "RELAY_TO_SOURCE_FAIL", e.getMessage());
                // 실패해도 다음 테이블 계속 처리 (요구사항 22)
            }
        }
        return successCount;
    }

    /**
     * 재처리 CLI(RetryService) 전용 진입점. 특정 테이블 하나만 재처리한다.
     * 일반 배치(run)와 동일한 처리 로직(processOneTable)을 재사용하되, 이력/알림도 동일하게 남긴다.
     */
    public int runForTable(String batchId, IfTableMng target) {
        LocalDateTime start = LocalDateTime.now();
        AtomicInteger progress = new AtomicInteger();
        try {
            int processed = processOneTable(target, progress);
            tableHistRepository.insert(success(batchId, target.getIfTableNm(), start, processed));
            return processed;
        } catch (Exception e) {
            log.error("중계->수급 재처리 실패. table={}, 실패 전까지 커밋된 건수={}", target.getIfTableNm(), progress.get(), e);
            tableHistRepository.insert(fail(batchId, target.getIfTableNm(), start, progress.get(), e.getMessage()));
            notificationService.notifyFailure(batchId, target.getIfTableNm(), "RETRY_RELAY_TO_SOURCE_FAIL", e.getMessage());
            throw e;
        }
    }

    /**
     * @param progress 청크가 커밋될 때마다 누적 처리 건수를 갱신한다. 실패 시 "어디까지 커밋됐는지" 를 이력에 남기기 위함.
     * @return 이번 실행에서 수급으로 적재(커밋)한 총 건수 (이미 적재되어 건너뛴 건 포함, 중계 SUCCESS_YN 갱신 기준)
     */
    private int processOneTable(IfTableMng target, AtomicInteger progress) {
        String ifTableNm = target.getIfTableNm();
        // 중계 DB(MariaDB)의 연계 테이블은 기본 스키마가 아닌 별도 스키마(KPIMS 등)에 위치하므로,
        // 중계 DB 를 대상으로 하는 SELECT/UPDATE 에는 스키마를 접두어로 붙인다. (예: KPIMS.IF_ETL_SUBSID)
        // 수급 DB 적재 대상 테이블명(ifTableNm)에는 이 접두어를 붙이지 않는다.
        String relayQualifiedTableNm = qualifyRelayTableName(ifTableNm);

        // 컬럼 구조는 수급 원본 테이블(SOURCE_TABLE_NM)을 ALL_TAB_COLUMNS 로 조회해서 얻는다.
        List<String> businessColumns = columnMetadataService.getBusinessColumnsForRelayToSource(target.getSourceTableNm());
        int chunkSize = props.getChunkSize();

        String selectSql = sqlBuilder.buildRelayChunkSelect(relayQualifiedTableNm, businessColumns);
        String insertSql = sqlBuilder.buildSourceIfInsert(ifTableNm, businessColumns);
        String successUpdateSql = sqlBuilder.buildRelaySuccessYnUpdate(relayQualifiedTableNm);

        long lastIfSeq = INITIAL_LAST_IF_SEQ;
        int total = 0;
        int chunkNo = 0;

        while (true) {
            // 1) 중계 DB 조회 (SUCCESS_YN='N', OCCRNC_DT 무관, IF_SEQ ASC, 청크 크기만큼만)
            List<IfEventRow> chunk = relayIfTableRepository.findChunk(selectSql, lastIfSeq, chunkSize);
            if (chunk.isEmpty()) {
                break;
            }

            List<Long> chunkSeqs = new ArrayList<>(chunk.size());
            for (IfEventRow row : chunk) {
                chunkSeqs.add(row.getIfSeq());
            }

            // 2) 수급 DB IF 테이블 적재 (JDBC 배치, IF_SEQ ASC 순서 그대로, 스킵/병합 없음) + COMMIT
            //    이미 수급에 적재된 IF_SEQ 는 건너뛴다 (직전 실행에서 중계 SUCCESS_YN 갱신만 실패한 경우 등).
            Set<Long> existingSeqs = sourceIfEventRepository.findExistingSeqs(ifTableNm, chunkSeqs);
            List<IfEventRow> rowsToInsert = new ArrayList<>(chunk.size());
            for (IfEventRow row : chunk) {
                if (!existingSeqs.contains(row.getIfSeq())) {
                    rowsToInsert.add(row);
                }
            }
            if (!rowsToInsert.isEmpty()) {
                sourceTx.executeWithoutResult(status ->
                        sourceIfEventRepository.insertBatch(insertSql, businessColumns, rowsToInsert));
            }

            // 3) 수급 커밋이 끝난 청크만 중계 DB 의 SUCCESS_YN 을 'Y' 로 갱신 + COMMIT
            relayTx.executeWithoutResult(status -> relayIfTableRepository.markSuccessBatch(successUpdateSql, chunkSeqs));

            lastIfSeq = chunkSeqs.get(chunkSeqs.size() - 1);
            total += chunk.size();
            progress.set(total);
            chunkNo++;

            if (chunkNo % PROGRESS_LOG_EVERY_CHUNKS == 0) {
                log.info("중계->수급 진행 중. table={}, 누적 처리={}건, 마지막 IF_SEQ={}", ifTableNm, total, lastIfSeq);
            }

            // 청크가 꽉 차지 않았다면 더 이상 남은 데이터가 없다.
            if (chunk.size() < chunkSize) {
                break;
            }
        }

        return total;
    }

    /** 중계 DB(MariaDB) 대상 SQL 에 스키마를 접두어로 붙인다. relay-schema 미설정 시 원본 테이블명 그대로 사용. */
    private String qualifyRelayTableName(String ifTableNm) {
        String schema = props.getRelaySchema();
        return (schema == null || schema.trim().isEmpty()) ? ifTableNm : schema.trim() + "." + ifTableNm;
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
