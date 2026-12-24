-- [IF/연계 상담내역사업장] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_CNSLT_BPLC (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_CNSLT_BPLC_SEQ)'
    , BPLC_ID           VARCHAR(10)     NOT NULL                                COMMENT '사업장ID'
    , TELNO             VARCHAR(20)     NOT NULL                                COMMENT '연락처'
    , CMPNM             VARCHAR(150)    NULL                                    COMMENT '상호'
    , RPRSNTV_ID        VARCHAR(10)     NULL                                    COMMENT '대표자ID'
    , RPRSNTV_NM        VARCHAR(100)    NULL                                    COMMENT '대표자명'
    , BIZRNO            VARCHAR(30)     NOT NULL                                COMMENT '사업자등록번호'
    , SIGUN_CODE        VARCHAR(20)     NULL                                    COMMENT '_시군코드'
    , MBTLNUM           VARCHAR(256)    NULL                                    COMMENT '_핸드폰번호'
    , FXNUM             VARCHAR(20)     NULL                                    COMMENT '팩스번호'
    , BLCLST_YN         VARCHAR(2)      NULL                                    COMMENT '블랙리스트여부'
    , BKMK_YN           VARCHAR(2)      NULL                                    COMMENT '중요여부'
    , TMPR_YN           VARCHAR(2)      NULL                                    COMMENT '임시사업장 여부'
    , REGISTER_ID       VARCHAR(20)     NULL                                    COMMENT '_최초등록자ID'
    , REGIST_DT         DATETIME        NULL                                    COMMENT '_최초등록시점'
    , REGIST_IP         VARCHAR(80)     NULL                                    COMMENT '_최초등록IP'
    , UPDUSR_ID         VARCHAR(20)     NULL                                    COMMENT '_최종수정자ID'
    , UPDT_DT           DATETIME        NULL                                    COMMENT '_최종수정시점'
    , UPDT_IP           VARCHAR(80)     NULL                                    COMMENT '_최종수정IP'
    , TMPR_MAPPING_YN   VARCHAR(2)      NULL                                    COMMENT '임시사업장매핑 여부'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATETIME, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 상담내역사업장';

CREATE INDEX IX_IF_MAS_CNSLT_BPLC_01 ON PETTXN.IF_MAS_CNSLT_BPLC (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_CNSLT_BPLC_02 ON PETTXN.IF_MAS_CNSLT_BPLC (OCCRNC_DT);