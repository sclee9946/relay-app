package com.relay.domain;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * IF/연계 테이블의 이벤트 1행을 표현한다.
 * 테이블마다 원본 컬럼 구성이 다르므로 특정 컬럼을 필드로 갖지 않고
 * LinkedHashMap(컬럼순서 보존) 으로 원본 컬럼 값들을 담는다.
 *
 * columns 에는 원본 테이블 컬럼(IF_SEQ, FLAG, OCCRNC_DT, SUCCESS_YN 제외)만 담기고,
 * IF_SEQ / FLAG / OCCRNC_DT 는 별도 필드로 명시적으로 다룬다. (요구사항 6, 10)
 */
public class IfEventRow {

    private long ifSeq;
    private String flag;              // I / U / D
    private java.time.LocalDateTime occrncDt;
    private final Map<String, Object> columns = new LinkedHashMap<>();

    public long getIfSeq() {
        return ifSeq;
    }

    public void setIfSeq(long ifSeq) {
        this.ifSeq = ifSeq;
    }

    public String getFlag() {
        return flag;
    }

    public void setFlag(String flag) {
        this.flag = flag;
    }

    public java.time.LocalDateTime getOccrncDt() {
        return occrncDt;
    }

    public void setOccrncDt(java.time.LocalDateTime occrncDt) {
        this.occrncDt = occrncDt;
    }

    public Map<String, Object> getColumns() {
        return columns;
    }

    public void putColumn(String name, Object value) {
        columns.put(name, value);
    }

    public Object getColumn(String name) {
        return columns.get(name);
    }
}
