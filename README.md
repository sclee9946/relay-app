# 중계 애플리케이션 (Relay Application)

수급보고시스템(Tibero 5) ↔ 중계 DB(MariaDB 11.4) 간 데이터를 배치로 전달하는 Spring Boot 애플리케이션입니다.
웹 화면/REST API 없이 순수 배치(스케줄러 + CLI)로만 동작합니다.

## 1. 기술 스택
- JDK 1.8, Spring Boot 2.7.18 (Java 8 을 지원하는 마지막 Spring Boot 2 라인)
- Maven, Spring JDBC (JdbcTemplate / NamedParameterJdbcTemplate)
- Tibero 5 (수급), MariaDB 11.4 (중계) - 두 DataSource 를 독립적으로 구성 (XA/JTA 미사용)

## 2. 빌드 전 준비
Tibero 5 JDBC 드라이버는 Maven Central 에 없는 상용 드라이버이므로, 직접 받아서 넣어주셔야 합니다.

```
lib/tibero5-jdbc.jar   <-- 이 경로에 Tibero JDBC 드라이버를 넣어주세요.
```

`src/main/resources/application.yml` 에서 아래 항목을 환경에 맞게 수정해주세요.
- `datasource.source.jdbc-url` / `datasource.relay.jdbc-url` (및 username/password) - HikariCP 는
  `url` 이 아니라 `jdbc-url` 프로퍼티를 요구하므로 반드시 `jdbc-url` 키를 사용해야 합니다.
- `relay-app.sms.*` - KT 문자 연동 정보 (아래 6번 항목 참고)
- `relay-app.chunk-size` - 대용량 처리용 청크 크기(기본 5000). 한 번에 읽고/적재/커밋하는 건수 (아래 4번 "대용량 처리" 참고).
- `relay-app.relay-schema` - 중계 DB(MariaDB)에서 연계 테이블이 위치한 스키마명 (예: `KPIMS`). 중계→수급(R2S)
  방향의 조회/수정 시에만 이 스키마를 테이블명 앞에 붙인다 (아래 4번 항목 참고).
- `relay-app.metadata-db-link` / `relay-app.metadata-db-link-owners` - 중계→수급(R2S) 컬럼 조회 시
  UNION 할 DB Link 명(예: `DL_DW`)과 그 너머 스키마(예: `PETDWH`) (아래 4번 항목 참고).

## 3. 빌드 / 실행

```bash
mvn clean package

# 배치 데몬 모드 (스케줄러가 application.yml 의 cron 설정에 따라 3시/4시/5시 자동 실행)
java -jar target/relay.jar

# 재처리 CLI 모드 (1회 실행 후 프로세스 종료)
#   java -jar relay.jar retry <YYYYMMDD> <TABLE_NAME|ALL> <S2R|R2S>
java -jar target/relay.jar retry 20260819 IF_MAS_BPLC S2R   # 수급->중계, 특정 테이블만
java -jar target/relay.jar retry 20260819 ALL S2R           # 수급->중계, 전체 테이블
java -jar target/relay.jar retry 20260819 IF_MAS_BPLC R2S   # 중계->수급, 특정 테이블만
java -jar target/relay.jar retry 20260819 ALL R2S           # 중계->수급, 전체 테이블

# 중계 DB 연계 테이블 정리 수동 실행 (1회 실행 후 프로세스 종료, 오전 8시 정기 배치와 동일 로직)
#   java -jar relay.jar cleanup [TABLE_NAME|ALL]    (인자 생략 시 ALL)
java -jar target/relay.jar cleanup                          # LINK='S2R' 전체 테이블 (90일 초과분 삭제)
java -jar target/relay.jar cleanup IF_MAS_BPLC              # 특정 테이블만
```

## 4. 연계 대상 테이블 관리 (TB_IF_TABLE_MNG) 와 LINK 컬럼

`TB_IF_TABLE_MNG` 에는 연계 방향을 구분하는 `LINK` 컬럼이 있으며, 값은 `S2R`(수급→중계) / `R2S`(중계→수급) 입니다.
각 배치는 자신의 방향에 해당하는 행만 조회합니다.

| TABLE_ID | SOURCE_TABLE_NM | IF_TABLE_NM | USE_YN | LINK |  (예시)
|---|---|---|---|---|
| 1 | TB_COM_CODE | IF_COM_CODE | Y | S2R |
| 2 | TB_OIL_PRICE_INFO | IF_OIL_PRICE_INFO | Y | R2S |

| | 수급 → 중계 (S2R) | 중계 → 수급 (R2S) |
|---|---|---|
| 실행 시각 | 새벽 1시 | 새벽 4시 |
| 대상 테이블 조회 | `USE_YN='Y' AND LINK='S2R'` | `USE_YN='Y' AND LINK='R2S'` |
| 컬럼 구조 조회 | `ALL_TAB_COLUMNS` (IF 테이블 기준, IF_SEQ/FLAG/OCCRNC_DT/SUCCESS_YN 제외) | `ALL_TAB_COLUMNS` UNION `ALL_TAB_COLUMNS@{metadata-db-link}` (`SOURCE_TABLE_NM` 수급 원본 테이블 기준, 동일하게 메타 컬럼 제외) |
| 데이터 조회 | 수급 `IF_TABLE_NM`, `OCCRNC_DT >= 전날 00:00 AND < 금일 00:00 AND SUCCESS_YN='N'`, `IF_SEQ ASC` | 중계 `IF_TABLE_NM`, `SUCCESS_YN='N'` (**OCCRNC_DT 와 무관**), `IF_SEQ ASC` |
| 적재 대상 | 중계 `IF_TABLE_NM` (`SUCCESS_YN='N'` 으로 적재, `IF_SEQ` PK 중복은 이미 적재된 것으로 간주) | 수급 `IF_TABLE_NM` (`SUCCESS_YN='N'` 으로 적재, 동일 `IF_SEQ` 가 이미 있으면 스킵) |
| 완료 처리 | 수급 IF 테이블의 `SUCCESS_YN='Y'` | 중계 연계 테이블의 `SUCCESS_YN='Y'` (삭제는 하지 않음, 타 시스템 담당) |
| 트랜잭션(커밋) 단위 | **청크 1개**(`chunk-size` 건) | **청크 1개**(`chunk-size` 건) |
| 실패 시 | 실패한 청크만 롤백(이전 청크는 커밋 유지) → 이력/에러로그 → 문자 → 다음 테이블 계속 | 좌동 |

- 연계 테이블 구조는 양쪽 DB 모두 `IF_SEQ, 원본컬럼 전체, FLAG, OCCRNC_DT, SUCCESS_YN` 입니다.
- **중계 DB 스키마**: 중계→수급(R2S)이 조회/수정하는 중계 DB의 연계 테이블은 접속 계정의 기본 스키마가 아닌
  `relay-app.relay-schema`(예: `KPIMS`)에 있습니다. R2S 의 SELECT/UPDATE 는 `KPIMS.IF_ETL_SUBSID` 처럼
  스키마를 접두어로 붙여서 실행합니다 (`RelayToSourceService.qualifyRelayTableName`). 수급→중계(S2R)가
  중계 DB에 적재할 때는 이 접두어를 붙이지 않습니다(별도 테이블/스키마이므로 영향 없음).
- `IF_SEQ` 는 어느 방향이든 원본 값을 그대로 유지하며, 이벤트는 `IF_SEQ ASC` 순서대로 스킵/병합 없이 전부 처리합니다.
- 컬럼은 오직 `ALL_TAB_COLUMNS` 로만 조회합니다 (`ALL_CONSTRAINTS`/`ALL_CONS_COLUMNS` 미사용).
  NUMBER 타입 컬럼(DATA_LENGTH 등)은 `rs.getInt()` + `wasNull()` 로 변환합니다.
  - 수급→중계(S2R): 접속한 스키마의 `ALL_TAB_COLUMNS` 만 조회합니다 (`ColumnMetaRepository.findColumns`).
  - 중계→수급(R2S): 접속한 스키마의 `ALL_TAB_COLUMNS` 와 DB Link(`relay-app.metadata-db-link`, 예: `DL_DW`)
    너머의 `ALL_TAB_COLUMNS@{dbLink}`(OWNER: `relay-app.metadata-db-link-owners`, 예: `PETDWH`) 를
    `UNION` 하여 조회합니다 (`ColumnMetaRepository.findColumnsForRelayToSource`,
    `ColumnMetadataService.getBusinessColumnsForRelayToSource`).
- 수급→중계의 조회 범위(전날 00:00 ~ 금일 00:00)는 의도적으로 고정된 설계이며 임의로 넓히지 않습니다.
  실패건은 문자 알림 후 관리자가 재처리 CLI 로 대응합니다.
- **대용량 처리 (하루 수백만 건 테이블)**: 테이블 전체를 메모리에 올리지 않고 `relay-app.chunk-size` 건씩 반복 처리합니다.
  (기존: 전체 조회 + 행 단위 INSERT/UPDATE + 테이블 단위 단일 트랜잭션 → 700만 건에서 GC/DB 대기로
  HikariCP `Thread starvation or clock leap detected` 발생)
  - 조회는 `IF_SEQ > 마지막 처리 IF_SEQ` 키셋 방식 + Top-N(Tibero `ROWNUM`, MariaDB `LIMIT`) 이라 `IF_SEQ ASC` 순서가 청크 간에도 유지됩니다.
  - INSERT / SUCCESS_YN UPDATE 는 JDBC `batchUpdate` 로 청크 단위 처리합니다.
  - 청크 처리 순서(XA 미사용): 대상 DB INSERT → 커밋 → 원본 SUCCESS_YN='Y' → 커밋.
  - **커밋 단위가 "테이블"에서 "청크"로 바뀌었습니다.** 테이블 처리 중 실패하면 앞 청크는 커밋된 채 남고(적재 완료 + SUCCESS_YN='Y'),
    실패한 청크만 롤백됩니다. 남은 건은 `SUCCESS_YN='N'` 이므로 재처리(retry)로 이어서 처리됩니다.
    실패 이력의 `PROCESS_CNT` 는 실패 전까지 커밋된 건수입니다.
  - S2R 의 중계 INSERT 는 `ON DUPLICATE KEY UPDATE IF_SEQ = IF_SEQ` 로 PK 중복만 건너뜁니다(그 외 오류는 그대로 실패).
    R2S 는 청크 단위로 `IF_SEQ IN (...)`(500개씩) 으로 수급 기존 적재 여부를 확인해 중복을 제외합니다.
  - 진행 상황은 20청크마다 로그로 남깁니다.
  - INSERT 는 청크 안에서 `relay-app.insert-batch-size`(기본 500행)씩 나눠 전송합니다(같은 트랜잭션, 커밋 단위는 청크 그대로).
    5000행을 한 패킷으로 보내면 MariaDB `max_allowed_packet` 초과 시 서버가 연결을 끊어 `Socket error / Connection reset` 이 발생할 수 있기 때문입니다.
  - `chunk-size` 를 10만처럼 크게 잡아도 동작하도록, JDBC fetch size 는 최대 5000, SUCCESS_YN UPDATE 는 5000행씩 나눠 전송합니다.
    청크가 클수록 메모리(힙)와 트랜잭션/언두 사용량이 커지므로 `-Xmx` 와 DB 부하를 보면서 조정하세요.
- 오전 8시 정리 배치는 `TB_IF_TABLE_MNG` 에서 `LINK='S2R'` 인 테이블(USE_YN 무관)을 조회해, **중계 DB** 의 같은 이름 연계 테이블에서
  `OCCRNC_DT` 가 `relay-app.if-data-retention-days`(90일)보다 오래된 데이터를 `cleanup-chunk-size` 건씩 삭제합니다.
  수급 DB 의 IF 테이블은 삭제하지 않습니다. 중계 DB 각 연계 테이블에 `OCCRNC_DT` 인덱스가 필요합니다.

## 5. 이력 / 실패 처리

| 대상 | 저장 위치 (수급 Tibero) | 비고 |
|---|---|---|
| 배치 실행 이력 | `TB_IF_BATCH_HIST` | 배치 1회 실행 단위 (`SOURCE_TO_RELAY`, `RELAY_TO_SOURCE`, `CLEANUP_IF_DATA`, `RETRY_S2R`, `RETRY_R2S`) |
| 테이블별 처리 이력 | `TB_IF_TABLE_HIST` | 테이블별 성공/실패, 처리 건수. `HIST_SEQ` 는 `TB_IF_TABLE_HIST_SEQ.NEXTVAL` 을 직접 채번해서 INSERT |
| 실패 상세 로그 | `TB_IF_ERROR_HIST` | `ERROR_SEQ` 는 `TB_IF_ERROR_HIST_SEQ.NEXTVAL` 을 직접 채번해서 INSERT |
| 문자 알림 | KT 문자 연동 테이블 | 아래 6번 참고 |

- **테이블 단위 실패**: 해당 테이블만 롤백하고 위 이력/에러로그/문자를 남긴 뒤 다음 테이블을 계속 처리합니다.
- **배치 자체 실패**(예: `TB_IF_TABLE_MNG` 조회 실패 등): 배치 이력을 `FAIL` 로 남기고, 에러로그/문자는
  테이블명을 `ALL` 로 기록해서 발송합니다.
- 수급→중계, 중계→수급 모두 동일한 방식으로 이력이 쌓이고 문자가 발송됩니다.

## 6. KT 문자 발송 연동

`SmsNotifyRepository` 가 아래 두 SQL 을 사용합니다.

1. 메시지 ID 채번: `SELECT {sequence-name}@{db-link} MSG_ID FROM DUAL`
2. 발송 요청 INSERT: `INSERT INTO {table-name}@{db-link} (MSG_ID, USER_ID, SCHEDULE_TYPE, SUBJECT, SMS_MSG, NOW_DATE, SEND_DATE, CALLBACK, DEST_COUNT, DEST_INFO, RESERVED1) VALUES (...)`
   - `MSG_ID` 는 컬럼 값과 `RESERVED1` 의 `'RELAY_'||LPAD(?,14,'0')` 두 곳에 바인딩됩니다.
   - 문자 내용은 `[배치 실패] batchId=..., table=...` 이며 UTF-8 기준 120byte 를 넘지 않도록 멀티바이트 경계를 보정해 자릅니다.

`db-link`, `sequence-name`, `table-name`, `user-id`, `callback-no`, `receiver-no` 는 모두
`application.yml: relay-app.sms.*` 로 관리하며 Java 코드에는 하드코딩하지 않습니다.

## 7. 재처리 (CLI)

```
CLI (retry <YYYYMMDD> <TABLE_NAME|ALL> <S2R|R2S>)
   -> RetryCliRunner
   -> RetryService.retry(targetDate, tableName, direction)
        direction=S2R -> SourceToRelayService.runForTable(...)   대상일(00:00~24:00) 의 SUCCESS_YN='N' 이벤트를 중계로 재적재
        direction=R2S -> RelayToSourceService.runForTable(...)   중계의 SUCCESS_YN='N' 데이터를 수급 IF 테이블로 재적재
```

- 지정하지 않은 반대 방향은 실행되지 않습니다.
- `TABLE_NAME` 에는 원본 테이블명 또는 IF 테이블명을 쓸 수 있고(해당 방향의 LINK 행만 검색), `ALL` 이면 해당 방향의
  `USE_YN='Y'` 전체 테이블을 순서대로 재처리합니다. `ALL` 에서 일부 테이블이 실패해도 나머지는 계속 처리하며,
  하나라도 실패했으면 배치 이력을 `FAIL` 로 남기고 종료 코드 1 로 끝납니다.
- R2S 는 `OCCRNC_DT` 와 무관하게 `SUCCESS_YN='N'` 전체를 처리하므로 날짜 인자는 사용되지 않습니다
  (CLI 형식 통일을 위해 형식만 검증합니다).
- `RetryService` 는 순수 서비스 메서드이므로 추후 REST 컨트롤러를 얇게 하나 추가하는 것만으로 API 전환이 가능합니다.

## 8. 요구사항 대비 설계 매핑

| 요구사항 | 구현 위치 |
|---|---|
| 배치 시간 설정값 관리 (4) | `application.yml: batch.schedule.*`, `BatchScheduler` |
| 연계 대상 테이블 동적 관리, 방향 구분 (5, 27) | `TB_IF_TABLE_MNG`(`LINK`), `IfTableMngRepository`, `LinkType` |
| 컬럼 동적 조회, ALL_TAB_COLUMNS 만 사용 (7, 28) | `ColumnMetaRepository`, `ColumnMetadataService`, `DynamicSqlBuilder` |
| IF_SEQ 순서 보장 (13) | 모든 SELECT 에 `ORDER BY IF_SEQ ASC`, 이벤트 스킵/병합 없음 |
| 수급→중계 전날 범위 (14) | `DateRange`, `DynamicSqlBuilder.buildIfEventSelect` |
| 중계→수급 SUCCESS_YN='N' 전체 | `DynamicSqlBuilder.buildRelaySelectUnprocessed` |
| 테이블별 트랜잭션 (15) | `SourceToRelayService`/`RelayToSourceService` 의 `TransactionTemplate` 을 테이블 루프 안에서 개별 실행 |
| XA 미사용, 커밋 순서 (16) | 두 Service 의 `processOneTable` 주석 참고 |
| 중복 적재 방지 (12, 18) | 중계: `IF_SEQ` PK + `DuplicateKeyException` 무시 / 수급: INSERT 전 `IF_SEQ` 존재 확인 (`SourceIfEventRepository.insertIfAbsent`) |
| 배치/테이블/에러 이력 (20, 21) | `BatchHistRepository`, `TableHistRepository`, `ErrorHistRepository` (`sql/history_tables_ddl.sql`) |
| 실패 시 알림 + 배치 계속 진행 (22, 23) | `NotificationService`(별도 트랜잭션으로 에러로그 + KT 문자), 테이블 단위 try-catch, `BatchScheduler`(배치 단위 실패) |
| 재처리 서비스 / CLI, 방향·ALL 지정 (24, 25) | `RetryService`, `RetryCliRunner` |
| IF 데이터 보관/정리 (26) | `CleanupService` (chunk 단위 batch delete) |

## 9. 디렉토리 구조
```
src/main/java/com/relay
 ├─ RelayApplication.java        메인 클래스
 ├─ config/                      DataSource, 배치 스케줄, 도메인 설정값 바인딩
 ├─ domain/                      IfTableMng, LinkType, ColumnMeta, IfEventRow, BatchHist 등
 ├─ repository/source/           Tibero(수급) 접근 계층
 ├─ repository/relay/            MariaDB(중계) 접근 계층
 ├─ service/                     핵심 배치 로직 (동적 SQL, 3개 배치, 재처리, 알림)
 ├─ scheduler/                   @Scheduled 스케줄러
 └─ cli/                         재처리 CLI 진입점
sql/history_tables_ddl.sql       애플리케이션 자체 이력 테이블 DDL (참고용, 트리거 없이 시퀀스만 필요)
```

## 10. 운영 반영 전 확인 사항
- **`TB_IF_TABLE_MNG.LINK` 값 채우기**: 배치는 `LINK = 'S2R'` / `'R2S'` 로만 조회하므로, 기존에 등록된 행의 `LINK` 가
  비어 있으면(NULL) 어느 배치에서도 조회되지 않습니다. 컬럼 추가 후 기존 행을 반드시 `S2R` 로 갱신해주세요.
  ```sql
  ALTER TABLE TB_IF_TABLE_MNG ADD (LINK VARCHAR2(3));
  UPDATE TB_IF_TABLE_MNG SET LINK = 'S2R' WHERE LINK IS NULL;   -- 기존 행 (필요 시 R2S 행은 별도 지정)
  COMMIT;
  ```
- **R2S 적재 대상 테이블**: 수급 DB 에 `IF_TABLE_NM` 테이블이 `IF_SEQ, 원본컬럼, FLAG, OCCRNC_DT, SUCCESS_YN` 구조로
  존재하고 `IF_SEQ` 가 PK 여야 합니다. R2S 는 수급 원본 업무 테이블이 아니라 이 IF 테이블에 적재합니다.
- **`relay-app.relay-schema`**: 실제 운영 환경의 중계 DB 스키마명과 일치하는지 확인해주세요. 스키마가 다르거나
  없으면(빈 값) 접두어 없이 테이블명 그대로 사용합니다.
- **`relay-app.metadata-db-link` / `metadata-db-link-owners`**: R2S 컬럼 조회 UNION 절에 사용되는 DB Link 명과
  그 너머 스키마(OWNER)가 실제 운영 환경과 일치하는지 확인해주세요.
- 연계 테이블(중계 DB)의 `SUCCESS_YN` 컬럼에 인덱스를 추가하는 것을 권장합니다 (`WHERE SUCCESS_YN='N'` 조회).
- (청크마다 `OCCRNC_DT`/`SUCCESS_YN`/`IF_SEQ` 조건으로 조회). 7백만 건 테이블은 `chunk-size` 를 3000~10000 사이에서 조정해 보세요.
- `application.yml` 의 `datasource.*.hikari:` 하위 키는 현재 HikariConfig 에 바인딩되지 않습니다(이번 수정 범위 아님).
- `sql/history_tables_ddl.sql` 의 시퀀스명(`{테이블명}_SEQ`)이 애플리케이션 조립 규칙과 일치하는지 확인해주세요.
- 본 프로젝트는 Tibero 드라이버 및 Maven Central 접근이 제한된 환경에서 작성되어 전체 빌드를 검증하지 못했습니다.
  `mvn clean package` 로 컴파일 확인 후 사용해주세요.
