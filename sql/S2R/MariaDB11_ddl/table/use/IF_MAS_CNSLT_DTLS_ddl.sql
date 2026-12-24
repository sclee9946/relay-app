-- [IF/연계 상담내역관리] 테이블 생성
CREATE TABLE IF NOT EXISTS PETTXN.IF_MAS_CNSLT_DTLS (
	  IF_SEQ			DECIMAL(19,0)   NOT NULL                                COMMENT '[연계] PK 시퀀스(IF_MAS_CNSLT_DTLS_SEQ)'
    , CNSLT_ID          VARCHAR(10)     NOT NULL                                COMMENT '상담내역ID'
    , ESNTL_ID          VARCHAR(20)     NULL                                    COMMENT '_고유아이디'
    , PROCESS_YM_WEEK   VARCHAR(6)      NULL                                    COMMENT '처리년월주'
    , CLOS_SE_CODE      VARCHAR(1)      NULL                                    COMMENT '마감구분코드'
    , FRST_CNSLT_DT     DATETIME        NULL                                    COMMENT '최초상담시간'
    , LAST_CNSLT_DT     DATETIME        NULL                                    COMMENT '상담완료시간'
    , BPLC_ID           VARCHAR(10)     NULL                                    COMMENT '사업장ID'
    , TELNO             VARCHAR(20)     NULL                                    COMMENT '연락처'
    , BIZRNO            VARCHAR(30)     NULL                                    COMMENT '사업자등록번호'
    , TRSMRCV_IO        VARCHAR(5)      NULL                                    COMMENT '송수신코드'
    , INQRY_SE_CODE     VARCHAR(4)      NULL                                    COMMENT '문의구분'
    , INQRY_DTLS        VARCHAR(4000)   NULL                                    COMMENT '문의세부내역'
    , UPDEPT_TKREQ_YN   VARCHAR(2)      NULL                                    COMMENT '상위부서통화요청여부'
    , CNSLTRSLT1        VARCHAR(4000)   NULL                                    COMMENT '1선상담결과'
    , CNSLTRSLT2        VARCHAR(4000)   NULL                                    COMMENT '2선상담결과'
    , ESNTL2_ID         VARCHAR(20)     NULL                                    COMMENT '2선담당자ID'
    , STTUS_SE_CODE     VARCHAR(4)      NULL                                    COMMENT '상담진행현황'
    , CALLRCV_YN        VARCHAR(2)      NULL                                    COMMENT '부재중여부'
    , REGISTER_ID       VARCHAR(20)     NULL                                    COMMENT '_최초등록자ID'
    , REGIST_DT         DATETIME        NULL                                    COMMENT '_최초등록시점'
    , REGIST_IP         VARCHAR(80)     NULL                                    COMMENT '_최초등록IP'
    , UPDUSR_ID         VARCHAR(20)     NULL                                    COMMENT '_최종수정자ID'
    , UPDT_DT           DATETIME        NULL                                    COMMENT '_최종수정시점'
    , UPDT_IP           VARCHAR(80)     NULL                                    COMMENT '_최종수정IP'
    , TMPR_MAPPING_YN   VARCHAR(2)      NULL                                    COMMENT '임시사업장매핑 여부'
    , BPLC_SE           VARCHAR(30)     NULL                                    COMMENT '사업장구분'
    , TCHNLGY_SPORT     VARCHAR(1000)   NULL                                    COMMENT '기술지원 요청사항'
	, FLAG				CHAR(1)			NOT NULL                                COMMENT '[연계] I: INSERT, U: UPDATETIME, D: DELETE'
	, OCCRNC_DT			DATETIME                    DEFAULT CURRENT_TIMESTAMP   COMMENT '[연계] 발생일시'
	, SUCCESS_YN		CHAR(1)						DEFAULT 'N'                 COMMENT '[연계] 성공여부'
	, PRIMARY KEY (IF_SEQ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='IF/연계 상담내역관리';

CREATE INDEX IX_IF_MAS_CNSLT_DTLS_01 ON PETTXN.IF_MAS_CNSLT_DTLS (SUCCESS_YN);
CREATE INDEX IX_IF_MAS_CNSLT_DTLS_02 ON PETTXN.IF_MAS_CNSLT_DTLS (OCCRNC_DT);