package com.relay;

import org.springframework.boot.WebApplicationType;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * 중계 애플리케이션 진입점.
 *
 * 두 가지 방식으로 기동된다.
 *  1) 배치 데몬 모드 : java -jar relay.jar
 *     -> 스케줄러(@Scheduled)가 application.yml 의 cron 설정에 따라 3시/4시/5시 배치를 자동 실행한다.
 *  2) 재처리 CLI 모드 : java -jar relay.jar retry 20260817 TB_COM_CODE
 *     -> {@link com.relay.cli.RetryCliRunner} 가 인자를 감지하여 1회성 재처리 후 프로세스를 종료한다.
 *     이 경우 스케줄러가 도는 것은 무의미하므로 CommandLineRunner 안에서 System.exit() 으로 종료한다.
 */
@SpringBootApplication
@EnableScheduling
public class RelayApplication {

    public static void main(String[] args) {
        new SpringApplicationBuilder(RelayApplication.class)
                .web(WebApplicationType.NONE) // 웹 화면/REST API 없음
                .run(args);
    }
}
