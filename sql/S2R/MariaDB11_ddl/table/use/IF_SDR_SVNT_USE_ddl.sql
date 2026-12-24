-- [IF/연계 용제사용] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_SDR_SVNT_USE (
	  IF_SEQ				DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_SDR_SVNT_USE_SEQ)'
	, BPLC_ID				VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, PRDUCT_CODE			VARCHAR(20)		NOT NULL                                COMMENT '제품코드'
	, CLOS_SE_CODE			VARCHAR(1)		NOT NULL                                COMMENT '마감구분코드'
	, USE_SE_CODE			VARCHAR(1)		NOT NULL                                COMMENT '사용구분코드'
	, USE_SN				DECIMAL(16,0)	NOT NULL                                COMMENT '사용순번'
	, PROCESS_YM_WEEK		VARCHAR(6)		NOT NULL                                COMMENT '처리년월주'
	, USE_QY				DECIMAL(15,3)	NULL                                    COMMENT '사용량'
	, PRDCTN_PRDUCT_CODE	VARCHAR(20)		NULL                                    COMMENT '생산제품코드'
	, PRDCTN_QY				DECIMAL(15,3)	NULL                                    COMMENT '생산량'
	, SVNT_MIXTR_RATE		DECIMAL(5,2)    NULL                                    COMMENT '용제혼합비율'
	, PRPOS					VARCHAR(4)		NULL                                    COMMENT '용도'
	, DSUSE_SVNT_QY			DECIMAL(15,3)	NULL                                    COMMENT '폐용제량'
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 용제사용';

CREATE INDEX IX_IF_SDR_SVNT_USE_01 ON PETTXN.IF_SDR_SVNT_USE (SUCCESS_YN);
CREATE INDEX IX_IF_SDR_SVNT_USE_02 ON PETTXN.IF_SDR_SVNT_USE (OCCRNC_DT);