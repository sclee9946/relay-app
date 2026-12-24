-- [IF/연계 취급유종] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_PRDCTN_PTRLMKND (
	  IF_SEQ				DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_PRDCTN_PTRLMKND_SEQ)'
	, BPLC_ID				VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, PRDUCT_CODE			VARCHAR(20)		NOT NULL                                COMMENT '제품코드'
	, APPLC_BEGIN_DE		VARCHAR(8)		NOT NULL                                COMMENT '적용시작일자'
	, APPLC_END_DE			VARCHAR(8)		NOT NULL                                COMMENT '적용종료일자'
	, PRDCTN_ABLTY_CPCTY	DECIMAL(15,3)	NULL                                    COMMENT '생산능력용량'
	, REGISTER_ID			VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT				DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP				VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID				VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT				DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP				VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, FLAG					CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT				DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN			CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 취급유종';

CREATE INDEX IX_IF_MAS_PRDCTN_PTRLMKND_01 ON PETTXN.IF_MAS_PRDCTN_PTRLMKND (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_PRDCTN_PTRLMKND_02 ON PETTXN.IF_MAS_PRDCTN_PTRLMKND (OCCRNC_DT);