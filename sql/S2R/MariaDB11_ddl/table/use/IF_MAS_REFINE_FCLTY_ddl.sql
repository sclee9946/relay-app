-- [IF/연계 정제시설] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_REFINE_FCLTY (
	  IF_SEQ				DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_REFINE_FCLTY_SEQ)'
	, BPLC_ID				VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, FCLTY_CODE			VARCHAR(20)		NOT NULL                                COMMENT '시설코드'
	, FCLTY_SN				DECIMAL(9,0)    NOT NULL                                COMMENT '시설순번'
	, APPLC_BEGIN_DE		VARCHAR(8)		NOT NULL                                COMMENT '적용시작일자'
	, APPLC_END_DE			VARCHAR(8)		NOT NULL                                COMMENT '적용종료일자'
	, DETAIL_FCLTY_NM		VARCHAR(60)		NULL                                    COMMENT '세부시설명'
	, REFINE_ABLTY_CPCTY	DECIMAL(15,3)	NULL                                    COMMENT '정제능력용량'
	, UNIT_CODE				VARCHAR(20)		NULL                                    COMMENT '단위코드'
	, BULD_MANAGE_NO		VARCHAR(30)		NULL                                    COMMENT '건물관리번호'
	, DETAIL_ADRES			VARCHAR(300)	NULL                                    COMMENT '상세주소'
	, TELNO					VARCHAR(20)		NULL                                    COMMENT '연락처'
	, STRWRK_PREARNGE_DE	VARCHAR(8)		NULL                                    COMMENT '착공예정일'
	, COMPET_PREARNGE_DE	VARCHAR(8)		NULL                                    COMMENT '완공예정일'
	, REGISTER_ID			VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT				DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP				VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID				VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT				DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP				VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, OFF_REGIST_DT			DATETIME        NULL                                    COMMENT '공문등록일자'
	, FLAG					CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT				DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN			CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 정제시설';

CREATE INDEX IX_IF_MAS_REFINE_FCLTY_01 ON PETTXN.IF_MAS_REFINE_FCLTY (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_REFINE_FCLTY_02 ON PETTXN.IF_MAS_REFINE_FCLTY (OCCRNC_DT);