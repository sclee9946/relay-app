-- [IF/연계 도로명주소코드] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_ROAD_ADDR (
	  IF_SEQ			DECIMAL(19,0)	NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_ROAD_ADDR_SEQ)'
	, NUM				VARCHAR(26)		NOT NULL                                COMMENT '관리번호'
	, ROAD_CODE			VARCHAR(12)		NOT NULL                                COMMENT '도로명코드'
	, EUP_SEQ			VARCHAR(2)		NOT NULL                                COMMENT '읍면동일련번호'
	, BASE_YN			VARCHAR(1)		NULL                                    COMMENT '지하여부(0:지상, 1:지하)'
	, BLDG_NO1			VARCHAR(5)		NULL                                    COMMENT '건물본번'
	, BLDG_NO2			VARCHAR(5)		NULL                                    COMMENT '건물부번'
	, BASIC_AREA_NO		VARCHAR(5)		NULL                                    COMMENT '기초구역번호'
	, CHNG_REASON_CODE	VARCHAR(2)		NULL                                    COMMENT '변경사유코드'
	, NOTI_DATE			VARCHAR(8)		NULL                                    COMMENT '고시일자'
	, PRE_ROAD_NAME		VARCHAR(40)		NULL                                    COMMENT '변경전도로명주소'
	, DTL_ADDR_YN		VARCHAR(1)		NULL                                    COMMENT '상세주소부여 여부(0:미부여, 1:부여)'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 도로명주소코드';

CREATE INDEX IX_IF_COM_ROAD_ADDR_01 ON PETTXN.IF_COM_ROAD_ADDR (SUCCESS_YN);
CREATE INDEX IX_IF_COM_ROAD_ADDR_02 ON PETTXN.IF_COM_ROAD_ADDR (OCCRNC_DT);