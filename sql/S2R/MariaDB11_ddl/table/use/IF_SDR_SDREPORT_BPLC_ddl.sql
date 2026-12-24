-- [IF/연계 수급보고사업장] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_SDR_SDREPORT_BPLC (
	  IF_SEQ					DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_SDR_SDREPORT_BPLC_SEQ)'
	, PROCESS_YM_WEEK			VARCHAR(6)		NOT NULL                                COMMENT '처리년월주'
	, CLOS_SE_CODE				VARCHAR(1)		NOT NULL                                COMMENT '마감구분코드'
	, BPLC_ID					VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, REPORT_TRGET_CODE			VARCHAR(1)		NOT NULL                                COMMENT '보고대상코드(1:OIL,2:SOLVENT)'
	, REPORT_AT					VARCHAR(1)		NULL                                    COMMENT '보고여부'
	, REGISTER_ID				VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT					DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP					VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID					VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT					DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP					VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, FILE_ID					VARCHAR(20)		NULL                                    COMMENT '_파일 아이디'
	, FLAG						CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT					DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN				CHAR(1)                     DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 수급보고사업장';

CREATE INDEX IX_IF_SDR_SDREPORT_BPLC_01 ON PETTXN.IF_SDR_SDREPORT_BPLC (SUCCESS_YN);
CREATE INDEX IX_IF_SDR_SDREPORT_BPLC_02 ON PETTXN.IF_SDR_SDREPORT_BPLC (OCCRNC_DT);