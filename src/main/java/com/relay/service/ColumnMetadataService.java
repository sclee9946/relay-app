package com.relay.service;

import com.relay.domain.ColumnMeta;
import com.relay.repository.source.ColumnMetaRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * ALL_TAB_COLUMNS 조회 결과를 캐시하여, 동일 배치 실행 내 반복 조회를 줄인다.
 * (테이블 구조는 배치 도중 바뀌지 않는다는 전제. 다음 배치 실행 시에는 새로 캐시가 채워진다 - 요청 스코프가 아닌
 *  애플리케이션 스코프이므로, 운영 중 컬럼 구조가 바뀌면 재기동을 권장한다.)
 */
@Service
public class ColumnMetadataService {

    private static final List<String> META_COLUMNS =
            java.util.Arrays.asList("IF_SEQ", "FLAG", "OCCRNC_DT", "SUCCESS_YN");

    private final ColumnMetaRepository columnMetaRepository;
    private final Map<String, List<String>> businessColumnCache = new ConcurrentHashMap<>();
    private final Map<String, List<String>> relayToSourceBusinessColumnCache = new ConcurrentHashMap<>();

    public ColumnMetadataService(ColumnMetaRepository columnMetaRepository) {
        this.columnMetaRepository = columnMetaRepository;
    }

    /**
     * 지정한 IF/연계 테이블 또는 원본 업무 테이블의 "업무 컬럼" 목록(IF_SEQ/FLAG/OCCRNC_DT/SUCCESS_YN 제외)을
     * COLUMN_ID 순서대로 반환한다. 수급->중계(S2R) 전용 - 접속한 스키마의 ALL_TAB_COLUMNS 만 사용한다.
     */
    public List<String> getBusinessColumns(String tableName) {
        return businessColumnCache.computeIfAbsent(tableName, tn -> {
            List<ColumnMeta> columns = columnMetaRepository.findColumns(tn);
            if (columns.isEmpty()) {
                throw new IllegalStateException("ALL_TAB_COLUMNS 에서 테이블을 찾을 수 없습니다: " + tn);
            }
            return toBusinessColumnNames(columns);
        });
    }

    /**
     * 중계->수급(R2S) 전용 - 접속한 스키마의 ALL_TAB_COLUMNS 와 DB Link 너머의 ALL_TAB_COLUMNS@{dbLink} 를
     * UNION 하여 조회한 컬럼 목록을 COLUMN_ID 순서대로 반환한다.
     */
    public List<String> getBusinessColumnsForRelayToSource(String tableName) {
        return relayToSourceBusinessColumnCache.computeIfAbsent(tableName, tn -> {
            List<ColumnMeta> columns = columnMetaRepository.findColumnsForRelayToSource(tn);
            if (columns.isEmpty()) {
                throw new IllegalStateException("ALL_TAB_COLUMNS(UNION 포함) 에서 테이블을 찾을 수 없습니다: " + tn);
            }
            return toBusinessColumnNames(columns);
        });
    }

    private List<String> toBusinessColumnNames(List<ColumnMeta> columns) {
        return columns.stream()
                .map(ColumnMeta::getColumnName)
                .filter(name -> !META_COLUMNS.contains(name.toUpperCase()))
                .collect(Collectors.toList());
    }

    /** 캐시 초기화 (테스트/운영 중 컬럼 구조 변경 대응용) */
    public void clearCache() {
        businessColumnCache.clear();
        relayToSourceBusinessColumnCache.clear();
    }
}

