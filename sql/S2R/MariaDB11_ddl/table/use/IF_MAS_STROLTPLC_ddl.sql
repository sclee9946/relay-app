-- [IF/연계 저유소] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_STROLTPLC (
	  IF_SEQ				DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_STROLTPLC_SEQ)'
	, BPLC_ID				VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, STROLTPLC_NO			VARCHAR(10)		NOT NULL                                COMMENT '저유소번호'
	, APPLC_BEGIN_DE		VARCHAR(8)		NOT NULL                                COMMENT '적용시작일자'
	, APPLC_END_DE			VARCHAR(8)		NOT NULL                                COMMENT '적용종료일자'
	, STROLTPLC_SE_CODE		VARCHAR(20)		NULL                                    COMMENT 'STROLTPLC_SE_CODE 미사용'
	, STROLTPLC_NM			VARCHAR(100)	NULL                                    COMMENT 'STROLTPLC_NM 미사용'
	, STROLTPLC_SIGUN_CODE	VARCHAR(20)		NULL                                    COMMENT 'STROLTPLC_SIGUN_CODE 미사용'
	, VIRTL_BIZRNO			VARCHAR(30)		NOT NULL                                COMMENT 'VIRTL_BIZRNO 미사용'
	, REGISTER_ID			VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT				DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP				VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID				VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT				DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP				VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, DETAIL_ADRES			VARCHAR(300)	NULL                                    COMMENT '상세주소'
	, FLAG					CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT				DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN			CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 저유소';

CREATE INDEX IX_IF_MAS_STROLTPLC_01 ON PETTXN.IF_MAS_STROLTPLC (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_STROLTPLC_02 ON PETTXN.IF_MAS_STROLTPLC (OCCRNC_DT);