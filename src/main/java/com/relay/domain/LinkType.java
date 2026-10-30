package com.relay.domain;

import com.relay.exception.RelayException;

/**
 * 연계 방향. TB_IF_TABLE_MNG.LINK 컬럼 값과 재처리 CLI 의 방향 인자로 사용된다.
 */
public enum LinkType {

    /** 수급 -> 중계 */
    S2R,

    /** 중계 -> 수급 */
    R2S;

    /** 대소문자 무관하게 S2R / R2S 문자열을 LinkType 으로 변환한다. */
    public static LinkType parse(String value) {
        try {
            return LinkType.valueOf(value.trim().toUpperCase());
        } catch (Exception e) {
            throw new RelayException("INVALID_DIRECTION",
                    "연계 방향은 S2R(수급->중계) 또는 R2S(중계->수급) 중 하나여야 합니다: " + value);
        }
    }
}
