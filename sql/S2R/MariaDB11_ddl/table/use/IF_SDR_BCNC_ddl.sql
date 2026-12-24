-- [IF/연계 거래처] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_SDR_BCNC (
	  IF_SEQ					DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_SDR_BCNC_SEQ)'
	, BCNC_ID					DECIMAL(22,0)	NOT NULL                                COMMENT '거래처ID'
	, BPLC_ID					VARCHAR(10)		NULL                                    COMMENT '사업장ID'
	, BCNC_SE_CODE				VARCHAR(1)		NULL                                    COMMENT '거래처구분코드'
	, BCNC_BPLC_ID				VARCHAR(10)		NULL                                    COMMENT '거래처사업장ID'
	, BCNC_NM					VARCHAR(150)	NULL                                    COMMENT '거래처명'
	, BCNC_SIGUN_CODE			VARCHAR(4)		NULL                                    COMMENT '거래처시군코드'
	, BCNC_CNTRWK_CMPNY_CODE	VARCHAR(20)		NULL                                    COMMENT '거래처공사회사코드'
	, BCNC_BIZCND_CODE			VARCHAR(20)		NULL                                    COMMENT '거래처업태코드'
	, BCNC_INDUTY_CODE			VARCHAR(20)		NULL                                    COMMENT '거래처업종코드'
	, BCNC_BIZRNO				VARCHAR(30)		NULL                                    COMMENT '거래처사업자등록번호'
	, BCNC_RPRSNTV_NM			VARCHAR(40)		NULL                                    COMMENT '거래처대표자명'
	, BCNC_BULD_MANAGE_NO		VARCHAR(30)		NULL                                    COMMENT '거래처건물관리번호'
	, BCNC_DETAIL_ADRES			VARCHAR(300)	NULL                                    COMMENT '거래처상세주소'
	, REGISTER_ID				VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT					DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP					VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID					VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT					DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP					VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, REPRSNT_TELNO				VARCHAR(20)		NULL                                    COMMENT '대표전화번호'
	, USE_AT					VARCHAR(1)		NULL                                    COMMENT '_사용여부'
	, CBPLC_NO					VARCHAR(4)		NULL                                    COMMENT '종사업장번호'
	, FLAG						CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT					DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN				CHAR(1)                     DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 거래처';

CREATE INDEX IX_IF_SDR_BCNC_01 ON PETTXN.IF_SDR_BCNC (SUCCESS_YN);
CREATE INDEX IX_IF_SDR_BCNC_02 ON PETTXN.IF_SDR_BCNC (OCCRNC_DT);