package com.relay.domain;

/**
 * TB_IF_TABLE_MNG (연계 대상 테이블 관리 테이블) 1 row.
 *
 * LINK 컬럼으로 연계 방향(S2R: 수급->중계, R2S: 중계->수급)을 구분한다.
 */
public class IfTableMng {

    private long tableId;
    private String sourceTableNm;   // 수급 원본 업무 테이블명 (컬럼 구조를 조회할 기준 테이블)
    private String ifTableNm;       // IF/연계 테이블명
    private String useYn;
    private String link;            // S2R / R2S

    public IfTableMng() {
    }

    public IfTableMng(long tableId, String sourceTableNm, String ifTableNm, String useYn, String link) {
        this.tableId = tableId;
        this.sourceTableNm = sourceTableNm;
        this.ifTableNm = ifTableNm;
        this.useYn = useYn;
        this.link = link;
    }

    public long getTableId() {
        return tableId;
    }

    public void setTableId(long tableId) {
        this.tableId = tableId;
    }

    public String getSourceTableNm() {
        return sourceTableNm;
    }

    public void setSourceTableNm(String sourceTableNm) {
        this.sourceTableNm = sourceTableNm;
    }

    public String getIfTableNm() {
        return ifTableNm;
    }

    public void setIfTableNm(String ifTableNm) {
        this.ifTableNm = ifTableNm;
    }

    public String getUseYn() {
        return useYn;
    }

    public void setUseYn(String useYn) {
        this.useYn = useYn;
    }

    public String getLink() {
        return link;
    }

    public void setLink(String link) {
        this.link = link;
    }

    public boolean isUsable() {
        return "Y".equalsIgnoreCase(useYn);
    }

    @Override
    public String toString() {
        return "IfTableMng{tableId=" + tableId + ", sourceTableNm='" + sourceTableNm
                + "', ifTableNm='" + ifTableNm + "', useYn='" + useYn + "', link='" + link + "'}";
    }
}
