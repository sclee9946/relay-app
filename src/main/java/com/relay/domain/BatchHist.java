package com.relay.domain;

import java.time.LocalDateTime;

/** TB_IF_BATCH_HIST - 배치 실행 이력 (요구사항 20) */
public class BatchHist {

    private String batchId;      // 배치 1회 실행을 식별하는 UUID/타임스탬프 기반 ID
    private String batchType;    // SOURCE_TO_RELAY / RELAY_TO_SOURCE / CLEANUP_IF_DATA / RETRY
    private LocalDateTime startDt;
    private LocalDateTime endDt;
    private String resultCd;     // SUCCESS / FAIL / PARTIAL_FAIL
    private LocalDateTime regDt;

    public BatchHist() {
    }

    public BatchHist(String batchId, String batchType, LocalDateTime startDt) {
        this.batchId = batchId;
        this.batchType = batchType;
        this.startDt = startDt;
    }

    public String getBatchId() {
        return batchId;
    }

    public void setBatchId(String batchId) {
        this.batchId = batchId;
    }

    public String getBatchType() {
        return batchType;
    }

    public void setBatchType(String batchType) {
        this.batchType = batchType;
    }

    public LocalDateTime getStartDt() {
        return startDt;
    }

    public void setStartDt(LocalDateTime startDt) {
        this.startDt = startDt;
    }

    public LocalDateTime getEndDt() {
        return endDt;
    }

    public void setEndDt(LocalDateTime endDt) {
        this.endDt = endDt;
    }

    public String getResultCd() {
        return resultCd;
    }

    public void setResultCd(String resultCd) {
        this.resultCd = resultCd;
    }

    public LocalDateTime getRegDt() {
        return regDt;
    }

    public void setRegDt(LocalDateTime regDt) {
        this.regDt = regDt;
    }
}
