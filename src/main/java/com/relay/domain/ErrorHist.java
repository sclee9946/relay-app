package com.relay.domain;

import java.time.LocalDateTime;

/**
 * TB_IF_ERROR_HIST - 실패 상세 로그 (요구사항 21).
 * 민감한 접속정보(DB 계정/비밀번호/커넥션 문자열 등)는 절대 여기에 저장하지 않는다.
 */
public class ErrorHist {

    private String batchId;
    private String tableNm;
    private String errorCd;
    private String errorMsg;
    private LocalDateTime errorDt;

    public ErrorHist() {
    }

    public ErrorHist(String batchId, String tableNm, String errorCd, String errorMsg, LocalDateTime errorDt) {
        this.batchId = batchId;
        this.tableNm = tableNm;
        this.errorCd = errorCd;
        this.errorMsg = errorMsg;
        this.errorDt = errorDt;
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

    public String getErrorCd() {
        return errorCd;
    }

    public void setErrorCd(String errorCd) {
        this.errorCd = errorCd;
    }

    public String getErrorMsg() {
        return errorMsg;
    }

    public void setErrorMsg(String errorMsg) {
        this.errorMsg = errorMsg;
    }

    public LocalDateTime getErrorDt() {
        return errorDt;
    }

    public void setErrorDt(LocalDateTime errorDt) {
        this.errorDt = errorDt;
    }
}
