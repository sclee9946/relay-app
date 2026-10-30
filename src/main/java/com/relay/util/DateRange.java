package com.relay.util;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 요구사항 14: 전날 00:00:00 이상 ~ 금일 00:00:00 미만.
 * 이 범위는 의도적으로 고정된 설계이며(실패건은 실패 로그/알림 후 관리자가 CLI 재처리로 대응),
 * 임의로 하한을 없애거나 범위를 넓히지 않는다. 수급->중계, 중계->수급 모두 동일하게 적용한다.
 */
public final class DateRange {

    private final LocalDateTime startDt;
    private final LocalDateTime endDt;

    private DateRange(LocalDateTime startDt, LocalDateTime endDt) {
        this.startDt = startDt;
        this.endDt = endDt;
    }

    public static DateRange yesterdayToToday(LocalDate today) {
        return new DateRange(today.minusDays(1).atStartOfDay(), today.atStartOfDay());
    }

    public LocalDateTime getStartDt() {
        return startDt;
    }

    public LocalDateTime getEndDt() {
        return endDt;
    }
}

