-- [IF/연계 정제업자(친환경정제원료) 월보고 출하] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_SDR_SDREPORT_RFNRD_SHIPMNT (
	  IF_SEQ					DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_SDR_SDREPORT_RFNRD_SHIPMNT_SEQ)'
	, CNTRWK_CMPNY_CODE			VARCHAR(20)		NULL                                    COMMENT '공사회사코드'
	, BIZRNO					VARCHAR(30)		NULL                                    COMMENT '사업자등록번호'
	, STROLTPLC_NO				VARCHAR(4)		NULL                                    COMMENT '저유소번호'
	, PRDUCT_CODE				VARCHAR(20)		NOT NULL                                COMMENT '제품코드'
	, PROCESS_YM_WEEK			VARCHAR(6)		NOT NULL                                COMMENT '처리년월주'
	, DELNG_DE					VARCHAR(8)		NULL                                    COMMENT '거래일자'
	, BCNC_BIZRNO				VARCHAR(30)		NULL                                    COMMENT '거래처사업자등록번호'
	, BCNC_SIGUN_CODE			VARCHAR(4)		NULL                                    COMMENT '거래처시군코드'
	, BCNC_BIZCND_CODE			VARCHAR(20)		NULL                                    COMMENT '거래처업태코드'
	, DELNG_STLE_CODE			VARCHAR(20)		NULL                                    COMMENT '거래형태코드'
	, TAXXPT_SE_CODE			VARCHAR(20)		NULL                                    COMMENT '면세구분코드'
	, TRNSP_MN_CODE				VARCHAR(20)		NULL                                    COMMENT '수송수단코드'
	, SHIPMNT_QY				DECIMAL(15,3)	NULL                                    COMMENT '출하량'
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 정제업자(친환경정제원료) 월보고 출하';

CREATE INDEX IX_IF_SDR_SDREPORT_RFNRD_SHIPMNT_01 ON PETTXN.IF_SDR_SDREPORT_RFNRD_SHIPMNT (SUCCESS_YN);
CREATE INDEX IX_IF_SDR_SDREPORT_RFNRD_SHIPMNT_02 ON PETTXN.IF_SDR_SDREPORT_RFNRD_SHIPMNT (OCCRNC_DT);