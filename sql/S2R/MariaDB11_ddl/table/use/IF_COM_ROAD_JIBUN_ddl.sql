-- [IF/연계 지번정보] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_ROAD_JIBUN (
	  IF_SEQ			DECIMAL(19,0)	NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_ROAD_JIBUN_SEQ)'
	, NUM				VARCHAR(25)		NOT NULL                                COMMENT '관리번호'
	, DONG_CODE			VARCHAR(10)		NOT NULL                                COMMENT '행정동 코드'
	, SIDO_NAME			VARCHAR(60)		NOT NULL                                COMMENT '시도명'
	, GUGUN_NAME		VARCHAR(30)		NULL                                    COMMENT '시군구명'
	, EUP_NAME			VARCHAR(150)	NULL                                    COMMENT '읍면동명'
	, RI_NAME			VARCHAR(30)		NULL                                    COMMENT '법정리명'
	, SAN_YN			VARCHAR(1)		NOT NULL                                COMMENT '산여부(0:대지, 1:산)'
	, DELE_YN			VARCHAR(1)		NOT NULL                                COMMENT '대표여부(0:일반, 1:대표(지번)'
	, JI_NO1			DECIMAL(37,0)	NOT NULL                                COMMENT '지번본번(번지)'
	, JI_NO2			DECIMAL(37,0)	NOT NULL                                COMMENT '지번부번(호)'
	, SEQ				DECIMAL(37,0)	NOT NULL                                COMMENT '_일련변호'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 지번정보';

CREATE INDEX IX_IF_COM_ROAD_JIBUN_01 ON PETTXN.IF_COM_ROAD_JIBUN (SUCCESS_YN);
CREATE INDEX IX_IF_COM_ROAD_JIBUN_02 ON PETTXN.IF_COM_ROAD_JIBUN (OCCRNC_DT);