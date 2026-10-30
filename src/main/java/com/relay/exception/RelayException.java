package com.relay.exception;

/** 테이블 단위 처리 실패를 나타내는 공통 예외. 발생 시 해당 테이블만 롤백/스킵되고 배치는 계속 진행된다. */
public class RelayException extends RuntimeException {

    private final String errorCd;

    public RelayException(String errorCd, String message, Throwable cause) {
        super(message, cause);
        this.errorCd = errorCd;
    }

    public RelayException(String errorCd, String message) {
        super(message);
        this.errorCd = errorCd;
    }

    public String getErrorCd() {
        return errorCd;
    }
}
