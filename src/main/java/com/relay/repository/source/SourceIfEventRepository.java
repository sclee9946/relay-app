package com.relay.repository.source;

import com.relay.domain.IfEventRow;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.PreparedStatementSetter;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSetMetaData;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 수급(Tibero) IF 테이블에 대한 접근.
 * - 수급->중계: 미처리 이벤트를 청크 단위로 조회, 처리 완료된 이벤트의 SUCCESS_YN 갱신
 * - 중계->수급: 중계 DB 에서 가져온 이벤트를 IF 테이블에 청크 단위로 배치 적재
 *
 * 컬럼이 테이블마다 다르므로 ResultSetMetaData 를 이용해 동적으로 IfEventRow 를 채운다.
 */
@Repository
public class SourceIfEventRepository {

    /** IN 절 하나에 넣을 최대 개수 (Oracle 계열 IN 리스트 1000개 제한 대비) */
    private static final int IN_LIST_LIMIT = 500;

    /** 청크가 매우 커도 JDBC fetch size 는 이 값을 넘기지 않는다 (드라이버가 fetch size 만큼 버퍼를 잡아 메모리를 과다 사용하는 것 방지) */
    private static final int MAX_FETCH_SIZE = 5000;

    /** SUCCESS_YN 갱신(UPDATE) 을 한 번에 전송할 최대 행 수 */
    private static final int UPDATE_BATCH_SIZE = 5000;

    /** INSERT 를 한 번에 전송할 최대 행 수 (청크 전체를 한 번에 보내지 않고 나눠서 전송, 같은 트랜잭션 안) */
    @Value("${relay-app.insert-batch-size:500}")
    private int insertBatchSize = 500;

    private final JdbcTemplate sourceJdbcTemplate;

    public SourceIfEventRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
    }

    /**
     * 수급->중계: 미처리(SUCCESS_YN='N') 이벤트를 IF_SEQ ASC 순으로 chunkSize 건만 조회한다.
     * (요구사항 13, 14 - 전날 00:00 ~ 금일 00:00 고정 범위, lastIfSeq 보다 큰 IF_SEQ 만 조회하는 키셋 페이징)
     * 한 번에 chunkSize 건을 가져오도록 fetch size 도 같이 지정해 DB 왕복 횟수를 줄인다.
     */
    public List<IfEventRow> findChunk(String selectSql, Timestamp startDt, Timestamp endDt,
                                       long lastIfSeq, int chunkSize) {
        PreparedStatementSetter pss = ps -> {
            ps.setFetchSize(Math.min(chunkSize, MAX_FETCH_SIZE));
            ps.setTimestamp(1, startDt);
            ps.setTimestamp(2, endDt);
            ps.setLong(3, lastIfSeq);
            ps.setInt(4, chunkSize);
        };
        return sourceJdbcTemplate.query(selectSql, pss, mapper());
    }

    /** 처리 완료된 IF_SEQ 들에 대해 SUCCESS_YN='Y' 로 배치 갱신 (요구사항 17) */
    public int[] markSuccessBatch(String updateSql, List<Long> ifSeqs) {
        List<Object[]> batchArgs = ifSeqs.stream().map(seq -> new Object[]{seq}).collect(Collectors.toList());
        List<int[]> results = new ArrayList<>();
        for (int from = 0; from < batchArgs.size(); from += UPDATE_BATCH_SIZE) {
            List<Object[]> part = batchArgs.subList(from, Math.min(from + UPDATE_BATCH_SIZE, batchArgs.size()));
            results.add(sourceJdbcTemplate.batchUpdate(updateSql, part));
        }
        int total = 0;
        for (int[] r : results) total += r.length;
        int[] all = new int[total];
        int pos = 0;
        for (int[] r : results) { System.arraycopy(r, 0, all, pos, r.length); pos += r.length; }
        return all;
    }

    /**
     * 중계->수급: 주어진 IF_SEQ 들 중 수급 IF 테이블에 이미 적재되어 있는 IF_SEQ 만 조회한다.
     * (직전 실행에서 수급 커밋은 됐으나 중계 SUCCESS_YN 갱신이 실패한 경우 등의 중복 적재 방지)
     * 행마다 존재 여부를 조회하면 청크 건수만큼 쿼리가 나가므로, IN 절로 묶어서 조회한다.
     */
    public Set<Long> findExistingSeqs(String ifTableName, List<Long> ifSeqs) {
        Set<Long> existing = new HashSet<>();
        for (int from = 0; from < ifSeqs.size(); from += IN_LIST_LIMIT) {
            List<Long> part = ifSeqs.subList(from, Math.min(from + IN_LIST_LIMIT, ifSeqs.size()));
            String placeholders = part.stream().map(s -> "?").collect(Collectors.joining(", "));
            String sql = "SELECT IF_SEQ FROM " + ifTableName + " WHERE IF_SEQ IN (" + placeholders + ")";
            existing.addAll(sourceJdbcTemplate.queryForList(sql, Long.class, part.toArray()));
        }
        return existing;
    }

    /**
     * 중계->수급: 청크 단위 이벤트를 수급 IF 테이블에 JDBC 배치로 적재한다.
     * 바인딩 순서: IF_SEQ, 업무컬럼..., FLAG, OCCRNC_DT (SUCCESS_YN 은 SQL 에서 'N' 고정)
     * Object[] 방식으로 넘기면 Spring 이 null 값을 드라이버에 맞게 안전하게 바인딩해준다.
     */
    public int[] insertBatch(String insertSql, List<String> businessColumns, List<IfEventRow> rows) {
        List<Object[]> batchArgs = new ArrayList<>(rows.size());
        for (IfEventRow row : rows) {
            Object[] args = new Object[businessColumns.size() + 3];
            int idx = 0;
            args[idx++] = row.getIfSeq();
            for (String col : businessColumns) {
                args[idx++] = row.getColumn(col);
            }
            args[idx++] = row.getFlag();
            args[idx] = row.getOccrncDt() == null ? null : Timestamp.valueOf(row.getOccrncDt());
            batchArgs.add(args);
        }
        List<int[]> results = new ArrayList<>();
        for (int from = 0; from < batchArgs.size(); from += insertBatchSize) {
            List<Object[]> part = batchArgs.subList(from, Math.min(from + insertBatchSize, batchArgs.size()));
            results.add(sourceJdbcTemplate.batchUpdate(insertSql, part));
        }
        int total = 0;
        for (int[] r : results) total += r.length;
        int[] all = new int[total];
        int pos = 0;
        for (int[] r : results) { System.arraycopy(r, 0, all, pos, r.length); pos += r.length; }
        return all;
    }

    /** 컬럼 라벨은 첫 행에서 한 번만 읽어 캐시하고, 이후 행에서는 재사용한다 (행마다 메타데이터 조회 방지). */
    private RowMapper<IfEventRow> mapper() {
        final String[][] labelsHolder = new String[1][];
        return (rs, rowNum) -> {
            String[] labels = labelsHolder[0];
            if (labels == null) {
                ResultSetMetaData md = rs.getMetaData();
                labels = new String[md.getColumnCount()];
                for (int i = 0; i < labels.length; i++) {
                    labels[i] = md.getColumnLabel(i + 1).toUpperCase();
                }
                labelsHolder[0] = labels;
            }

            IfEventRow row = new IfEventRow();
            for (int i = 0; i < labels.length; i++) {
                int col = i + 1;
                switch (labels[i]) {
                    case "IF_SEQ":
                        row.setIfSeq(rs.getLong(col));
                        break;
                    case "FLAG":
                        row.setFlag(rs.getString(col));
                        break;
                    case "OCCRNC_DT":
                        Timestamp ts = rs.getTimestamp(col);
                        row.setOccrncDt(ts == null ? null : ts.toLocalDateTime());
                        break;
                    default:
                        row.putColumn(labels[i], rs.getObject(col));
                }
            }
            return row;
        };
    }
}
