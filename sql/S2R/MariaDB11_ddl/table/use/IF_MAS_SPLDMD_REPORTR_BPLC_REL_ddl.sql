-- [IF/연계 수급보고자_사업장_관계] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                        COMMENT '[연계] PK 시퀀스(IF_MAS_SPLDMD_REPORTR_BPLC_REL_SEQ)'
    , USER_ID           VARCHAR(30)     NOT NULL                                        COMMENT '사용자ID'
    , BPLC_ID           VARCHAR(10)     NOT NULL                                        COMMENT '사업장ID'
    , APPLC_BEGIN_DE    VARCHAR(8)      NOT NULL                                        COMMENT '적용시작일자'
    , APPLC_END_DE      VARCHAR(8)      NOT NULL                                        COMMENT '적용종료일자'
    , REGISTER_ID       VARCHAR(20)     NULL                                            COMMENT '_최초등록자ID'
    , REGIST_DT         DATETIME        NULL                                            COMMENT '_최초등록시점'
    , REGIST_IP         VARCHAR(80)     NULL                                            COMMENT '_최초등록IP'
    , UPDUSR_ID         VARCHAR(20)     NULL                                            COMMENT '_최종수정자ID'
    , UPDT_DT           DATETIME        NULL                                            COMMENT '_최종수정시점'
    , UPDT_IP           VARCHAR(80)     NULL                                            COMMENT '_최종수정IP'
    , RPRSNTV_ID        VARCHAR(10)     NULL                                            COMMENT '대표자ID'
	, FLAG				CHAR(1)			NOT NULL                                        COMMENT '[연계] I: INSERT, U: UPDATETIME, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP           COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                         COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 수급보고자_사업장_관계';

CREATE INDEX IX_IF_MAS_SPLDMD_REPORTR_BPLC_REL_01 ON PETTXN.IF_COM_CODE (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_SPLDMD_REPORTR_BPLC_REL_02 ON PETTXN.IF_COM_CODE (OCCRNC_DT);