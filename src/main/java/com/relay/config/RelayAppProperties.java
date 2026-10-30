package com.relay.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@ConfigurationProperties(prefix = "relay-app")
public class RelayAppProperties {

    /** ALL_TAB_COLUMNS / ALL_CONSTRAINTS 조회 시 사용할 OWNER(스키마) 목록 */
    private List<String> sourceOwners;

    /** 연계 대상 테이블 관리 테이블명 (수급 DB) */
    private String ifTableMngName;

    /**
     * 중계 DB(MariaDB) 에서 연계 테이블이 위치한 스키마명.
     * 중계->수급(R2S) 방향은 중계 DB 접속 계정의 기본 스키마가 아닌 다른 스키마(KPIMS)의 테이블을 조회/수정해야
     * 하므로, 해당 스키마를 테이블명 앞에 붙여서 SQL 을 조립한다 (예: KPIMS.IF_ETL_SUBSID).
     * 수급->중계(S2R) 방향에서 중계 DB에 적재할 때는 이 접두어를 붙이지 않는다(적재 대상은 기본 스키마).
     */
    private String relaySchema;

    /**
     * 중계->수급(R2S) 컬럼 메타데이터 조회 시 UNION 대상이 되는 DB Link 명 (예: DL_DW).
     * ALL_TAB_COLUMNS@{metadataDbLink} 형태로 사용된다.
     */
    private String metadataDbLink;

    /**
     * ALL_TAB_COLUMNS@{metadataDbLink} 조회 시 사용할 OWNER(스키마) 목록 (예: PETDWH).
     * 로컬 ALL_TAB_COLUMNS 조회에 쓰이는 sourceOwners 와는 다른 스키마이므로 별도로 관리한다.
     */
    private List<String> metadataDbLinkOwners;

    /** IF 데이터 보관 기간(일) */
    private int ifDataRetentionDays;

    /** 정리 배치 1회 삭제 건수 */
    private int cleanupChunkSize;

    /**
     * 수급->중계(S2R), 중계->수급(R2S) 연계 시 한 번에 읽고, 적재하고, 커밋하는 청크 크기(건).
     * 하루 수백만 건이 쌓이는 테이블도 전체를 메모리에 올리지 않고 이 단위로 나누어 처리한다.
     * 값이 클수록 커밋/왕복 횟수는 줄지만 청크당 메모리와 트랜잭션 크기가 커진다. 기본값 5000.
     */
    private int chunkSize = 5000;

    private Sms sms = new Sms();
    private History history = new History();

    public List<String> getSourceOwners() {
        return sourceOwners;
    }

    public void setSourceOwners(List<String> sourceOwners) {
        this.sourceOwners = sourceOwners;
    }

    public String getIfTableMngName() {
        return ifTableMngName;
    }

    public void setIfTableMngName(String ifTableMngName) {
        this.ifTableMngName = ifTableMngName;
    }

    public String getRelaySchema() {
        return relaySchema;
    }

    public void setRelaySchema(String relaySchema) {
        this.relaySchema = relaySchema;
    }

    public String getMetadataDbLink() {
        return metadataDbLink;
    }

    public void setMetadataDbLink(String metadataDbLink) {
        this.metadataDbLink = metadataDbLink;
    }

    public List<String> getMetadataDbLinkOwners() {
        return metadataDbLinkOwners;
    }

    public void setMetadataDbLinkOwners(List<String> metadataDbLinkOwners) {
        this.metadataDbLinkOwners = metadataDbLinkOwners;
    }

    public int getIfDataRetentionDays() {
        return ifDataRetentionDays;
    }

    public void setIfDataRetentionDays(int ifDataRetentionDays) {
        this.ifDataRetentionDays = ifDataRetentionDays;
    }

    public int getCleanupChunkSize() {
        return cleanupChunkSize;
    }

    public void setCleanupChunkSize(int cleanupChunkSize) {
        this.cleanupChunkSize = cleanupChunkSize;
    }

    public int getChunkSize() {
        return chunkSize;
    }

    public void setChunkSize(int chunkSize) {
        this.chunkSize = chunkSize;
    }

    public Sms getSms() {
        return sms;
    }

    public void setSms(Sms sms) {
        this.sms = sms;
    }

    public History getHistory() {
        return history;
    }

    public void setHistory(History history) {
        this.history = history;
    }

    public static class Sms {
        private boolean enabled;
        /** KT 문자 연동용 DB Link 명 (예: DL_HOME) */
        private String dbLink;
        /** 메시지 ID 채번용 시퀀스명 (예: SDK_MMS_SEQ) */
        private String sequenceName;
        /** 문자 발송 요청 테이블명 (예: SDK_SMS_SEND) */
        private String tableName;
        /** KT 에서 지정받은 회원 ID */
        private String userId;
        /** 콜백(회신) 번호 */
        private String callbackNo;
        /** 수신자 휴대폰 번호 (DEST_INFO 에 '^' 접두 후 사용) */
        private String receiverNo;

        public boolean isEnabled() {
            return enabled;
        }

        public void setEnabled(boolean enabled) {
            this.enabled = enabled;
        }

        public String getDbLink() {
            return dbLink;
        }

        public void setDbLink(String dbLink) {
            this.dbLink = dbLink;
        }

        public String getSequenceName() {
            return sequenceName;
        }

        public void setSequenceName(String sequenceName) {
            this.sequenceName = sequenceName;
        }

        public String getTableName() {
            return tableName;
        }

        public void setTableName(String tableName) {
            this.tableName = tableName;
        }

        public String getUserId() {
            return userId;
        }

        public void setUserId(String userId) {
            this.userId = userId;
        }

        public String getCallbackNo() {
            return callbackNo;
        }

        public void setCallbackNo(String callbackNo) {
            this.callbackNo = callbackNo;
        }

        public String getReceiverNo() {
            return receiverNo;
        }

        public void setReceiverNo(String receiverNo) {
            this.receiverNo = receiverNo;
        }
    }

    public static class History {
        private String batchHistTable;
        private String tableHistTable;
        private String errorHistTable;

        public String getBatchHistTable() {
            return batchHistTable;
        }

        public void setBatchHistTable(String batchHistTable) {
            this.batchHistTable = batchHistTable;
        }

        public String getTableHistTable() {
            return tableHistTable;
        }

        public void setTableHistTable(String tableHistTable) {
            this.tableHistTable = tableHistTable;
        }

        public String getErrorHistTable() {
            return errorHistTable;
        }

        public void setErrorHistTable(String errorHistTable) {
            this.errorHistTable = errorHistTable;
        }
    }
}
