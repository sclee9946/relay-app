-- [IF/연계 도로명코드] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_ROAD (
	  IF_SEQ			DECIMAL(19,0)	NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_ROAD_SEQ)'
	, ROAD_CODE			VARCHAR(12)		NOT NULL                                COMMENT '도로명코드'
	, ROAD_NAME			VARCHAR(200)	NOT NULL                                COMMENT '도로명'
	, ROAD_NAME_ENG		VARCHAR(80)		NULL                                    COMMENT '도로명로마자'
	, EUP_SEQ			VARCHAR(2)		NOT NULL                                COMMENT '읍면동일련번호'
	, SIDO_NAME			VARCHAR(60)		NOT NULL                                COMMENT '시도명'
	, SIDO_NAME_ENG		VARCHAR(40)		NOT NULL                                COMMENT '시도 로마자'
	, SIGUN_NAME		VARCHAR(100)	NULL                                    COMMENT '시군구명'
	, SIGUN_NAME_ENG	VARCHAR(40)		NULL                                    COMMENT '시군구 로마자'
	, EUP_NAME			VARCHAR(150)	NULL                                    COMMENT '읍면동명'
	, EUP_NAME_ENG		VARCHAR(40)		NULL                                    COMMENT '읍면동 로마자'
	, EUP_FLAG			VARCHAR(1)		NOT NULL                                COMMENT '읍면동구분(0:읍면, 1:동, 2:미부여)'
	, EUP_CODE			VARCHAR(3)		NULL                                    COMMENT '읍면동코드'
	, USING_YN			VARCHAR(1)		NULL                                    COMMENT '사용여부'
	, CHNG_REASON		VARCHAR(1)		NULL                                    COMMENT '변경사유(0:도로명변경, 1:도로명폐지, 2:시도시군구, 3:읍면동, 4:영문도로명)'
	, CHNG_HIST			VARCHAR(14)		NULL                                    COMMENT '변경이력정보(도로명코드(12)+읍면동일련번호(2))'
	, NOTI_DATE			VARCHAR(8)		NULL                                    COMMENT '고시일자'
	, CANCLE_DATE		VARCHAR(8)		NULL                                    COMMENT '말소일자'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 도로명코드';

CREATE INDEX IX_IF_COM_ROAD_01 ON PETTXN.IF_COM_ROAD (SUCCESS_YN);
CREATE INDEX IX_IF_COM_ROAD_02 ON PETTXN.IF_COM_ROAD (OCCRNC_DT);