package com.relay.repository.relay;

import com.relay.domain.IfEventRow;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSetMetaData;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 중계 DB(MariaDB) 의 연계 테이블(IF_COM_CODE 등)에 대한 청크 단위 INSERT / SELECT / SUCCESS_YN 갱신.
 *
 * 연계 테이블도 수급 IF 테이블과 동일하게 IF_SEQ, 원본컬럼, FLAG, OCCRNC_DT, SUCCESS_YN 구조를 갖는다.
 * 중계->수급 적재가 완료되면 이 테이블의 SUCCESS_YN 을 'Y' 로 갱신하며, 실제 데이터 삭제는 이 애플리케이션의
 * 책임이 아니라 별도 타 시스템에서 수행한다.
 *
 * IF_SEQ 가 PK 이므로 이미 적재된 이벤트가 청크에 섞여 있어도 배치 전체가 실패하지 않도록,
 * INSERT 문 자체가 ON DUPLICATE KEY UPDATE 로 PK 충돌 행만 건너뛴다 (DynamicSqlBuilder.buildRelayInsert 참고).
 * (요구사항 12, 16, 18)
 */
@Repository
public class RelayIfTableRepository {

    /**
     * INSERT 를 한 번의 네트워크 전송(MariaDB bulk 패킷)으로 보낼 최대 행 수.
     * 청크(chunk-size) 전체를 한 패킷으로 보내면 max_allowed_packet 을 넘어 서버가 연결을 끊을 수 있어
     * (Socket error / Connection reset) 이 크기로 나눠서 전송한다. 같은 트랜잭션 안에서 실행되므로 커밋 단위는 그대로 청크다.
     */
    @Value("${relay-app.insert-batch-size:500}")
    private int insertBatchSize = 500;

    /** SUCCESS_YN 갱신(UPDATE) 을 한 번에 전송할 최대 행 수 */
    private static final int UPDATE_BATCH_SIZE = 5000;

    /**
     * 정리 배치 전용: OCCRNC_DT 가 cutoff 보다 오래된 행을 최대 chunkSize 건 삭제한다 (MariaDB DELETE ... LIMIT).
     * 한 번의 호출이 하나의 짧은 트랜잭션(auto-commit)이므로 대량 삭제로 인한 락/undo 부담을 청크 단위로 나눈다.
     * OCCRNC_DT 인덱스가 있어야 청크마다 전체 스캔하지 않는다.
     * 테이블명은 S2R 적재와 동일하게 접속 스키마 기준(스키마 접두어 없음)으로 사용한다.
     * @return 삭제된 건수
     */
    public int deleteOlderThan(String ifTableName, Timestamp cutoff, int chunkSize) {
        String sql = "DELETE FROM " + ifTableName + " WHERE OCCRNC_DT < ? LIMIT ?";
        return relayJdbcTemplate.update(sql, cutoff, chunkSize);
    }

    private final JdbcTemplate relayJdbcTemplate;

    public RelayIfTableRepository(@Qualifier("relayJdbcTemplate") JdbcTemplate relayJdbcTemplate) {
        this.relayJdbcTemplate = relayJdbcTemplate;
    }

    /**
     * 수급->중계: 청크 단위 이벤트를 연계 테이블에 JDBC 배치로 적재한다 (SUCCESS_YN 은 'N' 으로 초기 적재).
     * 바인딩 순서: IF_SEQ, 업무컬럼..., FLAG, OCCRNC_DT, SUCCESS_YN
     */
    public int[] insertBatch(String insertSql, List<String> businessColumns, List<IfEventRow> rows) {
        List<Object[]> batchArgs = new ArrayList<>(rows.size());
        for (IfEventRow row : rows) {
            Object[] args = new Object[businessColumns.size() + 4];
            int idx = 0;
            args[idx++] = row.getIfSeq();
            for (String col : businessColumns) {
                args[idx++] = row.getColumn(col);
            }
            args[idx++] = row.getFlag();
            args[idx++] = row.getOccrncDt() == null ? null : Timestamp.valueOf(row.getOccrncDt());
            args[idx] = "N"; // SUCCESS_YN 초기값
            batchArgs.add(args);
        }
        List<int[]> results = new ArrayList<>();
        for (int from = 0; from < batchArgs.size(); from += insertBatchSize) {
            List<Object[]> part = batchArgs.subList(from, Math.min(from + insertBatchSize, batchArgs.size()));
            results.add(relayJdbcTemplate.batchUpdate(insertSql, part));
        }
        return flatten(results);
    }

    private static int[] flatten(List<int[]> parts) {
        int total = 0;
        for (int[] p : parts) total += p.length;
        int[] all = new int[total];
        int pos = 0;
        for (int[] p : parts) { System.arraycopy(p, 0, all, pos, p.length); pos += p.length; }
        return all;
    }

    /**
     * 중계->수급: 연계 테이블에서 OCCRNC_DT 와 무관하게 미처리(SUCCESS_YN='N') 이벤트를
     * IF_SEQ ASC 순으로 chunkSize 건만 조회한다 (lastIfSeq 보다 큰 IF_SEQ 만 조회하는 키셋 페이징).
     */
    public List<IfEventRow> findChunk(String selectSql, long lastIfSeq, int chunkSize) {
        return relayJdbcTemplate.query(selectSql, mapper(), lastIfSeq, chunkSize);
    }

    /** 수급 적재가 완료된 행들의 SUCCESS_YN 을 'Y' 로 배치 갱신 (삭제는 타 시스템 담당) */
    public int[] markSuccessBatch(String updateSql, List<Long> ifSeqs) {
        List<Object[]> batchArgs = ifSeqs.stream().map(seq -> new Object[]{seq}).collect(Collectors.toList());
        List<int[]> results = new ArrayList<>();
        for (int from = 0; from < batchArgs.size(); from += UPDATE_BATCH_SIZE) {
            List<Object[]> part = batchArgs.subList(from, Math.min(from + UPDATE_BATCH_SIZE, batchArgs.size()));
            results.add(relayJdbcTemplate.batchUpdate(updateSql, part));
        }
        return flatten(results);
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
