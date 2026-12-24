-- [IF/연계 주유기점검현황] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_FACILITY_KTC (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_FACILITY_KTC_SEQ)'
	, CMPNM             VARCHAR(150)    NOT NULL                                COMMENT '상호'
	, BIZRNO            VARCHAR(30)     NULL                                    COMMENT '사업자번호'
	, DETAIL_ADRES      VARCHAR(200)    NULL                                    COMMENT '상세주소'
	, BULD_CMP          VARCHAR(150)    NULL                                    COMMENT '제작회사'
	, VESS_NO           VARCHAR(50)     NULL                                    COMMENT '기물번호'
	, KTC_END_DE        VARCHAR(20)     NULL                                    COMMENT '점검완료일'
	, KTC_YEAR          VARCHAR(8)      NULL                                    COMMENT '점검연도'
	, KTC_MONTH         VARCHAR(8)      NULL                                    COMMENT '점검월'
	, TEL_NO            VARCHAR(20)     NULL                                    COMMENT '전화번호'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 주유기점검현황';

CREATE INDEX IX_IF_MAS_FACILITY_KTC_01 ON PETTXN.IF_MAS_FACILITY_KTC (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_FACILITY_KTC_02 ON PETTXN.IF_MAS_FACILITY_KTC (OCCRNC_DT);