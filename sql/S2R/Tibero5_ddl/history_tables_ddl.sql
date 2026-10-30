-- =====================================================================
-- 중계 애플리케이션이 사용하는 이력/알림 테이블 DDL (참고용, Tibero 5)
-- 요구사항 문서의 DB 작업(Trigger, TB_IF_TABLE_MNG, 연계 테이블, 시퀀스)은
-- 사용자께서 직접 생성하시는 것으로 안내받았으며, 아래 테이블들은 "애플리케이션 자체 이력 관리용"으로
-- 새로 필요한 오브젝트이므로 참고 스크립트로 함께 제공합니다. 실제 생성은 DBA/운영자가 검토 후 진행해 주세요.
-- =====================================================================

======================================================================================================================================
======================================================================================================================================
======================================================================================================================================

-- [연계 대상 테이블 관리] 테이블 생성
CREATE TABLE PETTXN.TB_IF_TABLE_MNG (
	  TABLE_ID			NUMBER		    NOT NULL
	, SOURCE_TABLE_NM	VARCHAR(50)	    NOT NULL
	, IF_TABLE_NM		VARCHAR(50)	    NOT NULL
	, LINK				CHAR(3)		    NOT NULL
	, BIGO              VARCHAR(1000)
	, USE_YN			CHAR(1)					    DEFAULT 'Y'
	, REGIST_DT			DATE					    DEFAULT SYSDATE
	, UPDT_DT			DATE
	, CONSTRAINT PK_TB_IF_TABLE_MNG PRIMARY KEY (TABLE_ID)
);

-- [연계 대상 테이블 관리] 테이블 코멘트 생성
COMMENT ON TABLE PETTXN.TB_IF_TABLE_MNG IS '연계 대상 테이블 관리';

-- [연계 대상 테이블 관리] 테이블 컬럼 코멘트 생성
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.TABLE_ID IS '테이블 ID';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.SOURCE_TABLE_NM IS '원본 테이블명';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.IF_TABLE_NM IS 'IF/연계 테이블명';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.LINK IS '연계구분(S2R:수급→중계,R2S:중계→수급)';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.BIGO IS '비고';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.USE_YN IS '사용여부';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.REGIST_DT IS '등록일시';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_MNG.UPDT_DT IS '수정일시';

-- [연계 대상 테이블 관리] 테이블 권한 부여
GRANT SELECT ON PETTXN.TB_IF_TABLE_MNG TO PETRWTXN;
GRANT INSERT ON PETTXN.TB_IF_TABLE_MNG TO PETRWTXN;
GRANT UPDATE ON PETTXN.TB_IF_TABLE_MNG TO PETRWTXN;
GRANT DELETE ON PETTXN.TB_IF_TABLE_MNG TO PETRWTXN;

-- [연계 대상 테이블 관리] 테이블 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_TABLE_MNG FOR PETTXN.TB_IF_TABLE_MNG;

-- [연계 대상 테이블 관리] 테이블 시퀀스 생성
CREATE SEQUENCE PETTXN.TB_IF_TABLE_MNG_SEQ
START WITH 1
INCREMENT BY 1
MINVALUE 1
MAXVALUE 999
NOCYCLE
CACHE 20
NOORDER;

-- [연계 대상 테이블 관리] 테이블 시퀀스 권한 부여
GRANT SELECT ON PETTXN.TB_IF_TABLE_MNG_SEQ TO PETRWTXN;

-- [연계 대상 테이블 관리] 테이블 시퀀스 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_TABLE_MNG_SEQ FOR PETTXN.TB_IF_TABLE_MNG_SEQ;

======================================================================================================================================
======================================================================================================================================
======================================================================================================================================

-- [배치 실행 이력] 테이블 생성
CREATE TABLE PETTXN.TB_IF_BATCH_HIST (
      BATCH_ID		VARCHAR(100)	NOT NULL
    , BATCH_TYPE	VARCHAR(50)		NOT NULL	-- SOURCE_TO_RELAY / RELAY_TO_SOURCE / CLEANUP_IF_DATA / RETRY
    , START_DT		DATE            NOT NULL
    , END_DT		DATE
    , RESULT_CD		VARCHAR(20)					-- SUCCESS / FAIL
    , REG_DT		DATE			NOT NULL
    , CONSTRAINT PK_TB_IF_BATCH_HIST PRIMARY KEY (BATCH_ID)
);

-- [배치 실행 이력] 테이블 코멘트 생성
COMMENT ON TABLE PETTXN.TB_IF_BATCH_HIST IS '배치 실행 이력';

-- [배치 실행 이력] 테이블 컬럼 코멘트 생성
COMMENT ON COLUMN PETTXN.TB_IF_BATCH_HIST.BATCH_ID IS '배치 ID';
COMMENT ON COLUMN PETTXN.TB_IF_BATCH_HIST.BATCH_TYPE IS '배치 타입';
COMMENT ON COLUMN PETTXN.TB_IF_BATCH_HIST.START_DT IS '배치시작일시';
COMMENT ON COLUMN PETTXN.TB_IF_BATCH_HIST.END_DT IS '배치종료일시';
COMMENT ON COLUMN PETTXN.TB_IF_BATCH_HIST.RESULT_CD IS '결과코드';
COMMENT ON COLUMN PETTXN.TB_IF_BATCH_HIST.REG_DT IS '등록일시';

-- [배치 실행 이력] 테이블 권한 부여
GRANT SELECT ON PETTXN.TB_IF_BATCH_HIST TO PETRWTXN;
GRANT INSERT ON PETTXN.TB_IF_BATCH_HIST TO PETRWTXN;
GRANT UPDATE ON PETTXN.TB_IF_BATCH_HIST TO PETRWTXN;
GRANT DELETE ON PETTXN.TB_IF_BATCH_HIST TO PETRWTXN;

-- [배치 실행 이력] 테이블 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_BATCH_HIST FOR PETTXN.TB_IF_BATCH_HIST;

======================================================================================================================================
======================================================================================================================================
======================================================================================================================================

-- [테이블별 처리 이력] 테이블 생성
CREATE TABLE PETTXN.TB_IF_TABLE_HIST (
      HIST_SEQ		NUMBER			NOT NULL
    , BATCH_ID		VARCHAR(100)	NOT NULL
    , TABLE_NM		VARCHAR(100)	NOT NULL
    , START_DT		DATE			NOT NULL
    , END_DT		DATE
    , PROCESS_CNT	NUMBER			DEFAULT 0
    , RESULT_CD		VARCHAR(20)				-- SUCCESS / FAIL
    , ERROR_MSG		VARCHAR(2000)
    , REG_DT		DATE			NOT NULL
    , CONSTRAINT PK_TB_IF_TABLE_HIST PRIMARY KEY (HIST_SEQ)
);

-- [테이블별 처리 이력] 테이블 코멘트 생성
COMMENT ON TABLE PETTXN.TB_IF_TABLE_HIST IS '테이블별 처리 이력';

-- [테이블별 처리 이력] 테이블 컬럼 코멘트 생성
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.HIST_SEQ IS '이력 시퀀스';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.BATCH_ID IS '배치 ID';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.TABLE_NM IS '테이블명';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.START_DT IS '처리시작일시';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.END_DT IS '처리종료일시';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.PROCESS_CNT IS '건(수)';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.RESULT_CD IS '결과코드';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.ERROR_MSG IS '에러 메세지';
COMMENT ON COLUMN PETTXN.TB_IF_TABLE_HIST.REG_DT IS '등록일시';

-- [테이블별 처리 이력] 테이블 권한 부여
GRANT SELECT ON PETTXN.TB_IF_TABLE_HIST TO PETRWTXN;
GRANT INSERT ON PETTXN.TB_IF_TABLE_HIST TO PETRWTXN;
GRANT UPDATE ON PETTXN.TB_IF_TABLE_HIST TO PETRWTXN;
GRANT DELETE ON PETTXN.TB_IF_TABLE_HIST TO PETRWTXN;

-- [테이블별 처리 이력] 테이블 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_TABLE_HIST FOR PETTXN.TB_IF_TABLE_HIST;

-- [테이블별 처리 이력] 테이블 시퀀스 생성
CREATE SEQUENCE PETTXN.TB_IF_TABLE_HIST_SEQ
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOMAXVALUE
NOCYCLE
CACHE 20
NOORDER;

-- [테이블별 처리 이력] 테이블 시퀀스 권한 부여
GRANT SELECT ON PETTXN.TB_IF_TABLE_HIST_SEQ TO PETRWTXN;

-- [테이블별 처리 이력] 테이블 시퀀스 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_TABLE_HIST_SEQ FOR PETTXN.TB_IF_TABLE_HIST_SEQ;

======================================================================================================================================
======================================================================================================================================
======================================================================================================================================

-- [실패 상세 로그] 테이블 생성
CREATE TABLE PETTXN.TB_IF_ERROR_HIST (
      ERROR_SEQ		NUMBER			NOT NULL
    , BATCH_ID		VARCHAR(100)	NOT NULL
    , TABLE_NM		VARCHAR(100)	NOT NULL
    , ERROR_CD		VARCHAR(50)
    , ERROR_MSG		VARCHAR(2000)
    , ERROR_DT		DATE			NOT NULL
    , CONSTRAINT PK_TB_IF_ERROR_HIST PRIMARY KEY (ERROR_SEQ)
);

-- [실패 상세 로그] 테이블 코멘트 생성
COMMENT ON TABLE PETTXN.TB_IF_ERROR_HIST IS '실패 상세 로그';

-- [실패 상세 로그] 테이블 컬럼 코멘트 생성
COMMENT ON COLUMN PETTXN.TB_IF_ERROR_HIST.ERROR_SEQ IS '에러 시퀀스';
COMMENT ON COLUMN PETTXN.TB_IF_ERROR_HIST.BATCH_ID IS '배치 ID';
COMMENT ON COLUMN PETTXN.TB_IF_ERROR_HIST.TABLE_NM IS '테이블명';
COMMENT ON COLUMN PETTXN.TB_IF_ERROR_HIST.ERROR_CD IS '에러코드';
COMMENT ON COLUMN PETTXN.TB_IF_ERROR_HIST.ERROR_MSG IS '에러 메세지';
COMMENT ON COLUMN PETTXN.TB_IF_ERROR_HIST.ERROR_DT IS '에러일시';

-- [실패 상세 로그] 테이블 권한 부여
GRANT SELECT ON PETTXN.TB_IF_ERROR_HIST TO PETRWTXN;
GRANT INSERT ON PETTXN.TB_IF_ERROR_HIST TO PETRWTXN;
GRANT UPDATE ON PETTXN.TB_IF_ERROR_HIST TO PETRWTXN;
GRANT DELETE ON PETTXN.TB_IF_ERROR_HIST TO PETRWTXN;

-- [실패 상세 로그] 테이블 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_ERROR_HIST FOR PETTXN.TB_IF_ERROR_HIST;

-- [실패 상세 로그] 테이블 시퀀스 생성
CREATE SEQUENCE PETTXN.TB_IF_ERROR_HIST_SEQ
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOMAXVALUE
NOCYCLE
CACHE 20
NOORDER;

-- [실패 상세 로그] 테이블 시퀀스 권한 부여
GRANT SELECT ON PETTXN.TB_IF_ERROR_HIST_SEQ TO PETRWTXN;

-- [실패 상세 로그] 테이블 시퀀스 SYNONYM 설정
CREATE OR REPLACE SYNONYM PETRWTXN.TB_IF_ERROR_HIST_SEQ FOR PETTXN.TB_IF_ERROR_HIST_SEQ;

======================================================================================================================================
======================================================================================================================================
======================================================================================================================================

-- 예시 : COMMENT ON COLUMN PETTXN.IF_MAS_BPLC.TABLE_ID IS '테이블 ID';
SELECT 'COMMENT ON COLUMN PETTXN.IF' || SUBSTR(A.TABLE_NAME, 3, LENGTH(A.TABLE_NAME)) || '.' || A.COLUMN_NAME || ' IS ''' || A.COMMENTS || ''';' AS COMMENT_NM
FROM  ALL_COL_COMMENTS A
	, ALL_TAB_COLUMNS B
WHERE 1 = 1
  AND A.OWNER = B.OWNER
  AND A.TABLE_NAME = B.TABLE_NAME
  AND A.COLUMN_NAME = B.COLUMN_NAME
  AND A.OWNER IN ('PETTXN', 'PETRWTXN')
  AND A.TABLE_NAME = 'TB_MAS_BPLC'
ORDER BY B.COLUMN_ID;

======================================================================================================================================
======================================================================================================================================
======================================================================================================================================
