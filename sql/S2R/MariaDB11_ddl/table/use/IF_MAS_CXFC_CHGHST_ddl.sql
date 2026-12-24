-- [IF/연계 대표자 변경이력] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_CXFC_CHGHST (
	  IF_SEQ						DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_CXFC_SEQ)'
	, RPRSNTV_ID					VARCHAR(10)		NOT NULL                                COMMENT '대표자ID'
	, SPNSHT_ID						DECIMAL(22,0)	NOT NULL                                COMMENT '스냅샷ID'
	, RPRSNTV_NM					VARCHAR(100)	NULL                                    COMMENT '대표자명'
	, BIZRNO						VARCHAR(30)		NULL                                    COMMENT '사업자등록번호'
	, JURIRNO						VARCHAR(30)		NULL                                    COMMENT '법인등록번호'
	, RPRSNTV_BRTHDY				VARCHAR(8)		NULL                                    COMMENT '대표자생년월일'
	, RPRSNTV_BDIGT_IHIDNUM			VARCHAR(32)		NULL                                    COMMENT '대표자뒷자리주민등록번호'
	, RPRSNTV_SEXDSTN_SE_CODE		VARCHAR(20)		NULL                                    COMMENT '대표자성별구분코드'
	, RPRSNTV_ADRES_BULD_MANAGE_NO	VARCHAR(30)		NULL                                    COMMENT '대표자주소건물관리번호'
	, RPRSNTV_DETAIL_ADRES			VARCHAR(300)	NULL                                    COMMENT '대표자상세주소'
	, RPRSNTV_TELNO					VARCHAR(20)		NULL                                    COMMENT '대표자전화번호'
	, BSNM_REGIST_DE				VARCHAR(8)		NULL                                    COMMENT '사업자등록일자'
	, REGISTER_ID					VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT						DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP						VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID						VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT						DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP						VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, FLAG							CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT                     DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN					CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, CONSTRAINT PK_IF_MAS_CXFC_CHGHST PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 대표자 변경이력';

CREATE INDEX IX_IF_MAS_CXFC_CHGHST_01 ON PETTXN.IF_MAS_CXFC_CHGHST (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_CXFC_CHGHST_02 ON PETTXN.IF_MAS_CXFC_CHGHST (OCCRNC_DT);