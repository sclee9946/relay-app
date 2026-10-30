package com.relay.config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.transaction.PlatformTransactionManager;

import javax.sql.DataSource;

/**
 * 수급(Tibero) / 중계(MariaDB) 두 DB에 대한 DataSource, JdbcTemplate, TransactionManager 를 각각 독립적으로 구성한다.
 *
 * 요구사항 16번: Tibero-MariaDB 간 XA/JTA 분산 트랜잭션은 사용하지 않는다.
 * 따라서 각 DB는 완전히 독립된 로컬 트랜잭션으로 관리되며,
 * "Tibero 조회 -> Maria INSERT/COMMIT -> Tibero SUCCESS_YN 갱신" 순서를 애플리케이션 레벨에서 보장한다.
 * (서비스 레이어에서 두 TransactionTemplate 을 순차적으로 사용)
 */
@Configuration
public class DataSourceConfig {

    // ---------------------------------------------------------------
    // 수급(Tibero) DataSource
    // ---------------------------------------------------------------
    @Bean
    @ConfigurationProperties(prefix = "datasource.source")
    public HikariConfig sourceHikariConfig() {
        return new HikariConfig();
    }

    @Bean(name = "sourceDataSource")
    public DataSource sourceDataSource(@Qualifier("sourceHikariConfig") HikariConfig sourceHikariConfig) {
        return new HikariDataSource(sourceHikariConfig);
    }

    @Bean(name = "sourceJdbcTemplate")
    public JdbcTemplate sourceJdbcTemplate(@Qualifier("sourceDataSource") DataSource sourceDataSource) {
        return new JdbcTemplate(sourceDataSource);
    }

    @Bean(name = "sourceNamedJdbcTemplate")
    public NamedParameterJdbcTemplate sourceNamedJdbcTemplate(@Qualifier("sourceDataSource") DataSource sourceDataSource) {
        return new NamedParameterJdbcTemplate(sourceDataSource);
    }

    @Bean(name = "sourceTransactionManager")
    public PlatformTransactionManager sourceTransactionManager(@Qualifier("sourceDataSource") DataSource sourceDataSource) {
        return new DataSourceTransactionManager(sourceDataSource);
    }

    // ---------------------------------------------------------------
    // 중계(MariaDB) DataSource
    // ---------------------------------------------------------------
    @Bean
    @ConfigurationProperties(prefix = "datasource.relay")
    public HikariConfig relayHikariConfig() {
        return new HikariConfig();
    }

    @Bean(name = "relayDataSource")
    public DataSource relayDataSource(@Qualifier("relayHikariConfig") HikariConfig relayHikariConfig) {
        return new HikariDataSource(relayHikariConfig);
    }

    @Bean(name = "relayJdbcTemplate")
    public JdbcTemplate relayJdbcTemplate(@Qualifier("relayDataSource") DataSource relayDataSource) {
        return new JdbcTemplate(relayDataSource);
    }

    @Bean(name = "relayNamedJdbcTemplate")
    public NamedParameterJdbcTemplate relayNamedJdbcTemplate(@Qualifier("relayDataSource") DataSource relayDataSource) {
        return new NamedParameterJdbcTemplate(relayDataSource);
    }

    @Bean(name = "relayTransactionManager")
    public PlatformTransactionManager relayTransactionManager(@Qualifier("relayDataSource") DataSource relayDataSource) {
        return new DataSourceTransactionManager(relayDataSource);
    }
}
