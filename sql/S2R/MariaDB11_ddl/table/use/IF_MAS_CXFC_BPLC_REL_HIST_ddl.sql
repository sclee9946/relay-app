-- [IF/연계 사업장-대표자 관계 이력] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_CXFC_BPLC_REL_HIST (
	  IF_SEQ				DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_CXFC_BPLC_REL_HIST_SEQ)'
	, BPLC_ID				VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, RPRSNTV_ID			VARCHAR(10)		NOT NULL                                COMMENT '대표자ID'
	, APPLC_BEGIN_DE		VARCHAR(8)		NOT NULL                                COMMENT '적용시작일자'
	, APPLC_END_DE			VARCHAR(8)		NOT NULL                                COMMENT '적용종료일자'
	, ENTRPS_STTUS_CODE		VARCHAR(20)		NULL                                    COMMENT '업체상태코드'
	, SPCS_NO				VARCHAR(4)		NULL                                    COMMENT '종번호'
	, REGISTER_ID			VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT				DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP				VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID				VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT				DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP				VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, OFF_REGIST_DT			DATETIME        NULL                                    COMMENT '공문등록일자'
	, PROCESS_YM_WEEK		VARCHAR(6)		NOT NULL                                COMMENT '처리년월주'
	, FLAG					CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT				DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN			CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 사업장-대표자 관계 이력';

CREATE INDEX IX_IF_MAS_CXFC_BPLC_REL_HIST_01 ON PETTXN.IF_MAS_CXFC_BPLC_REL_HIST (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_CXFC_BPLC_REL_HIST_02 ON PETTXN.IF_MAS_CXFC_BPLC_REL_HIST (OCCRNC_DT);