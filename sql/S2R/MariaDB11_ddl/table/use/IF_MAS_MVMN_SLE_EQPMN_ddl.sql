-- [IF/연계 이동판매장비] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_MVMN_SLE_EQPMN (
	  IF_SEQ					DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_MVMN_SLE_EQPMN_SEQ)'
	, BPLC_ID					VARCHAR(10)		NOT NULL                                COMMENT '사업장ID'
	, TRNSPRT_MN_CODE			VARCHAR(20)		NOT NULL                                COMMENT '운송수단코드'
	, EQPMN_SN					DECIMAL(10,0)	NOT NULL                                COMMENT '장비순번'
	, APPLC_BEGIN_DE			VARCHAR(8)		NOT NULL                                COMMENT '적용시작일자'
	, APPLC_END_DE				VARCHAR(8)		NOT NULL                                COMMENT '적용종료일자'
	, MVMN_SLE_EQPMN_STLE_CODE	VARCHAR(20)		NULL                                    COMMENT '이동판매장비형태코드'
	, MVMN_SLE_EQPMN_QY			DECIMAL(15,3)	NULL                                    COMMENT '이동판매장비용량'
	, MVMN_SLE_ATMB_NM			VARCHAR(50)		NULL                                    COMMENT '이동판매차명'
	, MVMN_SLE_VHCLE_NO			VARCHAR(30)		NULL                                    COMMENT '이동판매차량번호'
	, RM_CN						VARCHAR(1000)	NULL                                    COMMENT '비고내용'
	, REGISTER_ID				VARCHAR(20)		NULL                                    COMMENT '_최초등록자ID'
	, REGIST_DT					DATETIME        NULL                                    COMMENT '_최초등록시점'
	, REGIST_IP					VARCHAR(80)		NULL                                    COMMENT '_최초등록IP'
	, UPDUSR_ID					VARCHAR(20)		NULL                                    COMMENT '_최종수정자ID'
	, UPDT_DT					DATETIME        NULL                                    COMMENT '_최종수정시점'
	, UPDT_IP					VARCHAR(80)		NULL                                    COMMENT '_최종수정IP'
	, CAR_MNG_NO				VARCHAR(100)	NULL                                    COMMENT 'CAR_MNG_NO 미사용'
	, PRDUCT_CODE_NO1			VARCHAR(2)		NULL                                    COMMENT 'PRDUCT_CODE_NO1 미사용'
	, PRDUCT_CODE_NO2			VARCHAR(2)		NULL                                    COMMENT 'PRDUCT_CODE_NO2 미사용'
	, MIX_LOAD_YN				VARCHAR(10)		NULL                                    COMMENT '혼합적재여부'
	, LOAD_CNT					VARCHAR(10)		NULL                                    COMMENT '적재칸수'
	, CUBE_VOL1					VARCHAR(10)		NULL                                    COMMENT '칸별용량1'
	, CUBE_VOL2					VARCHAR(10)		NULL                                    COMMENT '칸별용량2'
	, CUBE_VOL3					VARCHAR(10)		NULL                                    COMMENT '칸별용량3'
	, CUBE_VOL4					VARCHAR(10)		NULL                                    COMMENT '칸별용량4'
	, CUBE_VOL5					VARCHAR(10)		NULL                                    COMMENT '칸별용량5'
	, REFUEL_CNT				VARCHAR(10)		NULL                                    COMMENT '주유기수'
	, FLAG						CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATE, D: DELETE'
	, OCCRNC_DT					DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN				CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 이동판매장비';

CREATE INDEX IX_IF_MAS_MVMN_SLE_EQPMN_01 ON PETTXN.IF_MAS_MVMN_SLE_EQPMN (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_MVMN_SLE_EQPMN_02 ON PETTXN.IF_MAS_MVMN_SLE_EQPMN (OCCRNC_DT);