-- [IF/연계 보고주차정보] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_IMW_SPLDMD_REPORT_FX (
	  IF_SEQ						DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_IMW_SPLDMD_REPORT_FX_SEQ)'
	, REPORT_TME_ID					DECIMAL			NOT NULL                                COMMENT '보고주차ID'
	, REPORT_YEAR					CHAR(4)			NULL                                    COMMENT '보고년도'
	, REPORT_MT						CHAR(2)			NULL                                    COMMENT '보고월'
	, REPORT_WKNO					DECIMAL			NULL                                    COMMENT '보고주차'
	, REPORT_WKNO_USE_AT			CHAR(1)			NULL                                    COMMENT '보고주차사용여부'
	, REPORT_PD_BEGIN_DAY			VARCHAR(8)		NULL                                    COMMENT '보고주차시작일'
	, REPORT_PD_END_DAY				VARCHAR(8)		NULL                                    COMMENT '보고주차마지막일'
	, SPLDMD_REPORT_CLOS_DAY		VARCHAR(8)		NULL                                    COMMENT '보고마감시작일'
	, SPLDMD_REPORT_LAST_CLOS_DAY	VARCHAR(8)		NULL                                    COMMENT '보고마감일'
	, REGISTER_ID					VARCHAR(20)		NULL                                    COMMENT '최초등록자ID'
	, REGIST_DATE					DATETIME        NULL                                    COMMENT '등록일자'
	, REGIST_IP						VARCHAR(80)		NULL                                    COMMENT '최초등록IP'
	, UPDUSR_ID						VARCHAR(20)		NULL                                    COMMENT '최종수정자ID'
	, UPDT_DATE						DATETIME        NULL                                    COMMENT '수정일자'
	, UPDT_IP						VARCHAR(20)		NULL                                    COMMENT '최종수정IP'
	, SPLDMD_REPORT_MTCLOS_DAY		VARCHAR(8)		NULL                                    COMMENT '월보고마감일'
	, SPLDMD_REPORT_MTCLOS_DAY_EX	VARCHAR(8)		NULL                                    COMMENT '실소비자월보고마감일'
	, FLAG							CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT						DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN					CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 보고주차정보';

CREATE INDEX IX_IF_IMW_SPLDMD_REPORT_FX_01 ON PETTXN.IF_IMW_SPLDMD_REPORT_FX (SUCCESS_YN);
CREATE INDEX IX_IF_IMW_SPLDMD_REPORT_FX_02 ON PETTXN.IF_IMW_SPLDMD_REPORT_FX (OCCRNC_DT);