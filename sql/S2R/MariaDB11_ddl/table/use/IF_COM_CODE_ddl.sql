-- [IF/연계 공통코드] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_CODE (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_CODE_SEQ)'
	, GROUP_CODE_ID		VARCHAR(20)		NOT NULL                                COMMENT '그룹 아이디'
	, CODE_ID			VARCHAR(20)		NOT NULL                                COMMENT '코드 아이디'
	, CODE_NM			VARCHAR(60)		NULL                                    COMMENT '코드명'
	, CODE_SN			DECIMAL(5,0)    NULL                                    COMMENT '코드 순서'
	, CODE_DC			VARCHAR(1000)	NULL                                    COMMENT '코드ID설명'
	, CODE_SE_CODE1		VARCHAR(20)		NULL                                    COMMENT '코드명'
	, CODE_SE_CODE2		VARCHAR(20)		NULL                                    COMMENT '코드명'
	, CODE_SE_CODE3		VARCHAR(20)		NULL                                    COMMENT '코드명'
	, CODE_SE_CODE4		VARCHAR(20)		NULL                                    COMMENT '코드명'
	, CODE_SE_CODE5		VARCHAR(20)		NULL                                    COMMENT '코드명'
	, CODE_SE_CODE6		VARCHAR(20)		NULL                                    COMMENT '코드명'
	, USE_AT			CHAR(1)			NULL                                    COMMENT '_사용여부'
	, REGISTER_ID		VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT			DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP			VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID			VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT			DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP			VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 공통코드';

CREATE INDEX IX_IF_COM_CODE_01 ON PETTXN.IF_COM_CODE (SUCCESS_YN);
CREATE INDEX IX_IF_COM_CODE_02 ON PETTXN.IF_COM_CODE (OCCRNC_DT);