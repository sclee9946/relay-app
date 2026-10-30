-- [IF/연계 사업장 좌표] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_BPLC_COORDINATE (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_BPLC_COORDINATE_SEQ)'
	, BPLC_ID			VARCHAR(10)     NOT NULL                                COMMENT '사업장ID'
	, LATITUDE			DECIMAL(16,13)	NOT NULL                                COMMENT '위도'
	, LONGITUDE			DECIMAL(16,13)	NOT NULL                                COMMENT '경도'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)                     DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 사업장 좌표';

CREATE INDEX IX_IF_MAS_BPLC_COORDINATE_01 ON PETTXN.IF_MAS_BPLC_COORDINATE (SUCCESS_YN);