-- [IF/연계 과세이상업소관리] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_TXN_WORK_MNG (
	  IF_SEQ				DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_TXN_WORK_MNG_SEQ)'
	, BPLC_ID				VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, PROCESS_YM_WEEK		VARCHAR(6)		NOT NULL                                COMMENT '처리년월주'
	, PRDUCT_CODE			VARCHAR(20)		NOT NULL                                COMMENT '제품코드'
	, SIGUN					VARCHAR(4)		NULL                                    COMMENT '시군'
	, PROCESS_YM_WEEK_START	VARCHAR(6)		NOT NULL                                COMMENT 'PROCESS_YM_WEEK_START 미사용'
	, PROCESS_YM_WEEK_END	VARCHAR(6)		NOT NULL                                COMMENT 'PROCESS_YM_WEEK_END 미사용'
	, BIGO					VARCHAR(4000)	NULL                                    COMMENT '비고'
	, REGISTER_ID			VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT				DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP				VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID				VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT				DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP				VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, RPRSNTV_NM			VARCHAR(100)	NULL                                    COMMENT '대표자명'
	, BIZRNO				VARCHAR(30)		NULL                                    COMMENT '사업자등록번호'
	, CMPNM					VARCHAR(150)	NULL                                    COMMENT '상호'
	, ADDR					VARCHAR(500)	NULL                                    COMMENT '주소'
	, FLAG					CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT				DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN			CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 과세이상업소관리';

CREATE INDEX IX_IF_TXN_WORK_MNG_01 ON PETTXN.IF_TXN_WORK_MNG (SUCCESS_YN);
CREATE INDEX IX_IF_TXN_WORK_MNG_02 ON PETTXN.IF_TXN_WORK_MNG (OCCRNC_DT);