-- [IF/연계 변경관리메타] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_CHMNGMT_META (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_CHMNGMT_META_SEQ)'
    , SPNSHT_ID         DECIMAL(22,0)   NOT NULL                                COMMENT '스냅샷ID'
    , TABLE_ID          VARCHAR(100)    NOT NULL                                COMMENT '테이블ID'
    , COLUMN_ID         VARCHAR(100)    NOT NULL                                COMMENT '컬럼ID'
    , BEFORE_VALUE      VARCHAR(4000)   NULL                                    COMMENT '이전값'
    , AFTER_VALUE       VARCHAR(4000)   NULL                                    COMMENT '이후값'
    , OUTPT_AT          VARCHAR(1)      NULL                                    COMMENT '출력여부'
    , REGISTER_ID       VARCHAR(20)     NULL                                    COMMENT '_최초등록자ID'
    , REGIST_DT         DATETIME        NULL                                    COMMENT '_최초등록시점'
    , REGIST_IP         VARCHAR(80)     NULL                                    COMMENT '_최초등록IP'
    , OFF_REGIST_DT     DATETIME        NULL                                    COMMENT '공문등록일자'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATETIME, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 변경관리메타';

CREATE INDEX IX_IF_MAS_CHMNGMT_META_01 ON PETTXN.IF_MAS_CHMNGMT_META (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_CHMNGMT_META_02 ON PETTXN.IF_MAS_CHMNGMT_META (OCCRNC_DT);