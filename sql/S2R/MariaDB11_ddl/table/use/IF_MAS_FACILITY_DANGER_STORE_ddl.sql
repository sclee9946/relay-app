-- [IF/연계 위험물 시설현황] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_FACILITY_DANGER_STORE (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_FACILITY_DANGER_STORE_SEQ)'
	, JURISDICTION_HQ	VARCHAR(150)	NULL                                    COMMENT '관할본부'
	, CMPNM				VARCHAR(150)	NULL                                    COMMENT '업체명'
	, ADRES_SIDO		VARCHAR(150)	NULL                                    COMMENT '업체주소(시도)'
	, ADRES_SIGUN		VARCHAR(150)	NULL                                    COMMENT '업체주소(시군구)'
	, ADRES_DETAIL		VARCHAR(300)	NULL                                    COMMENT '업체주소(세부주소)'
	, RPRSNTV_BIZRNO1	VARCHAR(3)		NULL                                    COMMENT '사업자등록번호 앞 3자리'
	, RPRSNTV_BIZRNO2	VARCHAR(2)		NULL                                    COMMENT '사업자등록번호 중간 2자리'
	, RPRSNTV_BIZRNO3	VARCHAR(5)		NULL                                    COMMENT '사업자등록번호 끝자리 5자리'
	, RPRSNTV_NM		VARCHAR(150)	NULL                                    COMMENT '대표자명'
	, DANGER_STORE_KND	VARCHAR(150)	NULL                                    COMMENT '제조소등 구분'
	, COMPET_NO			VARCHAR(150)	NULL                                    COMMENT '완공검사필증번호'
	, PETRLUM_KND		VARCHAR(150)	NULL                                    COMMENT '유별'
	, PRDUCT_NM			VARCHAR(150)	NULL                                    COMMENT '품명'
	, CHEMICALS_NM		VARCHAR(1000)	NULL                                    COMMENT '화학물질명 또는 제품명'
	, PERM_QY_STR		VARCHAR(300)	NULL                                    COMMENT '허가량 원본( 리터 or kg )'
	, PERM_QY			DECIMAL(15,3)	NULL                                    COMMENT '허가량 ( 리터 or kg )'
	, MVMN_SLE_VHCLE_NO	VARCHAR(150)	NULL                                    COMMENT '이동탱크 차량번호'
	, BPLC_ID			VARCHAR(10)		NULL                                    COMMENT '사업장ID'
	, REGISTER_ID		VARCHAR(20)		NULL                                    COMMENT '등록자_ID'
	, REGIST_DT			DATETIME        NULL                                    COMMENT '등록_일시'
	, REGIST_IP			VARCHAR(80)		NULL                                    COMMENT '등록_IP'
	, UPDUSR_ID			VARCHAR(20)		NULL                                    COMMENT '수정자_ID'
	, UPDT_DT			DATETIME        NULL                                    COMMENT '수정_일시'
	, UPDT_IP			VARCHAR(80)		NULL                                    COMMENT '수정_IP'
	, SUCC_YN           VARCHAR(1)		NULL                                    COMMENT '유효성검사 통과 여부'
	, ERROR_MESSAGE		VARCHAR(2000)	NULL                                    COMMENT '유효성검사 실패 이유'
	, MFDS_NO			VARCHAR(30)		NULL                                    COMMENT 'NO'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 위험물 시설현황';

CREATE INDEX IX_IF_MAS_FACILITY_DANGER_STORE_01 ON PETTXN.IF_MAS_FACILITY_DANGER_STORE (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_FACILITY_DANGER_STORE_02 ON PETTXN.IF_MAS_FACILITY_DANGER_STORE (OCCRNC_DT);