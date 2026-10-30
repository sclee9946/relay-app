package com.relay.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * 배치 실행 시간을 코드에 하드코딩하지 않고 application.yml 에서 관리하기 위한 바인딩 클래스.
 * (요구사항 4번)
 */
@Component
@ConfigurationProperties(prefix = "batch.schedule")
public class BatchScheduleProperties {

    private String sourceToRelay;
    private String relayToSource;
    private String cleanupIfData;

    public String getSourceToRelay() {
        return sourceToRelay;
    }

    public void setSourceToRelay(String sourceToRelay) {
        this.sourceToRelay = sourceToRelay;
    }

    public String getRelayToSource() {
        return relayToSource;
    }

    public void setRelayToSource(String relayToSource) {
        this.relayToSource = relayToSource;
    }

    public String getCleanupIfData() {
        return cleanupIfData;
    }

    public void setCleanupIfData(String cleanupIfData) {
        this.cleanupIfData = cleanupIfData;
    }
}
