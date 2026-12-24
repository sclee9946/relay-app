-- [IF/연계 정제업자(친환경정제원료) 월보고 총괄] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_SDR_SDREPORT_RFNRD_SMRIZE (
	  IF_SEQ					DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_SDR_SDREPORT_RFNRD_SMRIZE_SEQ)'
	, CNTRWK_CMPNY_CODE			VARCHAR(20)		NULL                                    COMMENT '공사회사코드'
	, BIZRNO					VARCHAR(30)		NULL                                    COMMENT '사업자등록번호'
	, STROLTPLC_NO				VARCHAR(4)		NULL                                    COMMENT '저유소번호'
	, PRDUCT_CODE				VARCHAR(20)		NOT NULL                                COMMENT '제품코드'
	, PROCESS_YM_WEEK			VARCHAR(6)		NOT NULL                                COMMENT '처리년월주'
	, BTMNT_INVNTRY_QY			DECIMAL(15,3)	NULL                                    COMMENT '월초재고량'
	, RCIV_QY					DECIMAL(15,3)	NULL                                    COMMENT '입하량'
	, PRDCTN_QY					DECIMAL(15,3)	NULL                                    COMMENT '생산량'
	, PRDUCT_ACCTO_MVMN_QY		DECIMAL(15,3)	NULL                                    COMMENT '제품간이동량'
	, MVMN_PRDUCT_QY			DECIMAL(15,3)	NULL                                    COMMENT '이동제품량'
	, REFINE_INPT_QY			DECIMAL(15,3)	NULL                                    COMMENT '정제투입량'
	, SHIPMNT_QY				DECIMAL(15,3)	NULL                                    COMMENT '출하량'
	, REFINE_FUEL_QY			DECIMAL(15,3)	NULL                                    COMMENT '정제연료량'
	, SELF_USE_QY				DECIMAL(15,3)	NULL                                    COMMENT '자기사용량'
	, ENMT_INVNTRY_QY			DECIMAL(15,3)	NULL                                    COMMENT '월말재고량'
	, UNIT_CODE					VARCHAR(20)		NULL                                    COMMENT '단위코드'
	, REGISTER_ID				VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT					DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP					VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID					VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT					DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP					VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, FLAG						CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT					DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN				CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 정제업자(친환경정제원료) 월보고 총괄';

CREATE INDEX IX_IF_SDR_SDREPORT_RFNRD_SMRIZE_01 ON PETTXN.IF_SDR_SDREPORT_RFNRD_SMRIZE (SUCCESS_YN);
CREATE INDEX IX_IF_SDR_SDREPORT_RFNRD_SMRIZE_02 ON PETTXN.IF_SDR_SDREPORT_RFNRD_SMRIZE (OCCRNC_DT);