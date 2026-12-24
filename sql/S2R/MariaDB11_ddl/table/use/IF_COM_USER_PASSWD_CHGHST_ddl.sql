-- [IF/연계 사용자비밀번호이력] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_USER_PASSWD_CHGHST (
	  IF_SEQ						DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_USER_PASSWD_CHGHST_SEQ)'
	, ESNTL_ID						VARCHAR(20)		NULL                                    COMMENT '_고유아이디'
	, PASSWD						VARCHAR(256)	NULL                                    COMMENT '사용자비밀번호'
	, BEGIN_DT						VARCHAR(8)		NULL                                    COMMENT 'BEGIN_DT 미사용'
	, END_DT						VARCHAR(8)		NULL                                    COMMENT 'END_DT 미사용'
	, FLAG							CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT						DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN					CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 사용자비밀번호이력';

CREATE INDEX IX_IF_COM_USER_PASSWD_CHGHST_01 ON PETTXN.IF_COM_USER_PASSWD_CHGHST (SUCCESS_YN);
CREATE INDEX IX_IF_COM_USER_PASSWD_CHGHST_02 ON PETTXN.IF_COM_USER_PASSWD_CHGHST (OCCRNC_DT);