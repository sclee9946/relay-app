package com.relay.domain;

import java.time.LocalDateTime;

/** TB_IF_TABLE_HIST - 테이블별 처리 이력 (요구사항 20) */
public class TableHist {

    private String batchId;
    private String tableNm;
    private LocalDateTime startDt;
    private LocalDateTime endDt;
    private int processCnt;
    private String resultCd;   // SUCCESS / FAIL
    private String errorMsg;
    private LocalDateTime regDt;

    public TableHist() {
    }

    public TableHist(String batchId, String tableNm, LocalDateTime startDt) {
        this.batchId = batchId;
        this.tableNm = tableNm;
        this.startDt = startDt;
    }

    public String getBatchId() {
        return batchId;
    }

    public void setBatchId(String batchId) {
        this.batchId = batchId;
    }

    public String getTableNm() {
        return tableNm;
    }

    public void setTableNm(String tableNm) {
        this.tableNm = tableNm;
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

    public int getProcessCnt() {
        return processCnt;
    }

    public void setProcessCnt(int processCnt) {
        this.processCnt = processCnt;
    }

    public String getResultCd() {
        return resultCd;
    }

    public void setResultCd(String resultCd) {
        this.resultCd = resultCd;
    }

    public String getErrorMsg() {
        return errorMsg;
    }

    public void setErrorMsg(String errorMsg) {
        this.errorMsg = errorMsg;
    }

    public LocalDateTime getRegDt() {
        return regDt;
    }

    public void setRegDt(LocalDateTime regDt) {
        this.regDt = regDt;
    }
}
