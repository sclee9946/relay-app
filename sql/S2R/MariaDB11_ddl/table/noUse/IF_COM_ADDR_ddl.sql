-- [IF/연계 수급주소정보] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_COM_ADDR (
	  IF_SEQ		DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_COM_ADDR_SEQ)'
	, ADDR_CODE		VARCHAR(10)		NOT NULL                                COMMENT '관리코드'
	, SIDO_NAME		VARCHAR(60)		NULL                                    COMMENT '시도명'
	, SIGUN_NAME	VARCHAR(100)	NULL                                    COMMENT '시군구명'
	, EUP_NAME		VARCHAR(150)	NULL                                    COMMENT '읍면동명'
	, ADDR_LVL		DECIMAL(1,0)    NULL                                    COMMENT '관리레벨'
	, SE_CODE1		VARCHAR(20)		NULL                                    COMMENT '참조코드1'
	, SE_CODE2		VARCHAR(20)		NULL                                    COMMENT '참조코드2'
	, SE_CODE3		VARCHAR(20)		NULL                                    COMMENT '참조코드3'
	, FLAG			CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT		DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN	CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 수급주소정보';