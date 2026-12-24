-- [IF/연계 부가정보] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_ROAD_INFO (
	  IF_SEQ			DECIMAL(19,0)	NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_ROAD_INFO_SEQ)'
	, NUM				VARCHAR(26)		NOT NULL                                COMMENT '관리번호'
	, DONG_CODE			VARCHAR(10)		NULL                                    COMMENT '행정동 코드'
	, DONG_NAME			VARCHAR(30)		NULL                                    COMMENT '행정동명'
	, ZIPCODE			VARCHAR(6)		NOT NULL                                COMMENT '우편번호'
	, ZIPCODE_NO		VARCHAR(3)		NULL                                    COMMENT '우편번호 일련번호'
	, DEST_NAME			VARCHAR(60)		NULL                                    COMMENT '다량배달처명'
	, BLDG_NAME			VARCHAR(60)		NULL                                    COMMENT '건축물대장 건물명'
	, SIGUN_BLDG_NAME	VARCHAR(300)	NULL                                    COMMENT '시군구 건물명'
	, APT_YN			VARCHAR(1)		NULL                                    COMMENT '공동주택여부(0:비공동주택, 1:공동주택)'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 부가정보';

CREATE INDEX IX_IF_COM_ROAD_INFO_01 ON PETTXN.IF_COM_ROAD_INFO (SUCCESS_YN);
CREATE INDEX IX_IF_COM_ROAD_INFO_02 ON PETTXN.IF_COM_ROAD_INFO (OCCRNC_DT);