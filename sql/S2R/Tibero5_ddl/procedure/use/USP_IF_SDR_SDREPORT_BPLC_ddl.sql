CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SDREPORT_BPLC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_BPLC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SDREPORT_BPLC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_BPLC 데이터 최근 3개월(12주) 적재
	INSERT INTO PETTXN.IF_SDR_SDREPORT_BPLC
	SELECT    PETTXN.IF_SDR_SDREPORT_BPLC_SEQ.NEXTVAL   AS IF_SEQ
            , T.*
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
    FROM  ( SELECT	  PROCESS_YM_WEEK
                    , CLOS_SE_CODE
                    , BPLC_ID
                    , REPORT_TRGET_CODE
                    , REPORT_AT
                    , REGISTER_ID
                    , REGIST_DT
                    , REGIST_IP
                    , UPDUSR_ID
                    , UPDT_DT
                    , UPDT_IP
                    , FILE_ID
            FROM PETTXN.TB_SDR_SDREPORT_BPLC
            WHERE 1 = 1
              AND CLOS_SE_CODE = '1'
              AND PROCESS_YM_WEEK BETWEEN TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM')AND TO_CHAR(SYSDATE, 'YYYYMM')
            UNION ALL
            SELECT	  PROCESS_YM_WEEK
                    , CLOS_SE_CODE
                    , BPLC_ID
                    , REPORT_TRGET_CODE
                    , REPORT_AT
                    , REGISTER_ID
                    , REGIST_DT
                    , REGIST_IP
                    , UPDUSR_ID
                    , UPDT_DT
                    , UPDT_IP
                    , FILE_ID
            FROM PETTXN.TB_SDR_SDREPORT_BPLC
            WHERE 1 = 1
              AND CLOS_SE_CODE = '2'
              AND PROCESS_YM_WEEK BETWEEN (	SELECT X.REPORT_YEAR || LPAD(X.REPORT_WKNO, 2, '0')
                                            FROM PETIMW.TB_IMW_SPLDMD_REPORT_FX X
                                            WHERE 1 = 1
                                              AND TO_CHAR(SYSDATE - 84, 'YYYYMMDD') BETWEEN X.REPORT_PD_BEGIN_DAY AND X.REPORT_PD_END_DAY	)
                                      AND (	SELECT X.REPORT_YEAR || LPAD(X.REPORT_WKNO, 2, '0')
                                            FROM PETIMW.TB_IMW_SPLDMD_REPORT_FX X
                                            WHERE 1 = 1
                                              AND TO_CHAR(SYSDATE - 7, 'YYYYMMDD') BETWEEN X.REPORT_PD_BEGIN_DAY AND X.REPORT_PD_END_DAY	)   ) T;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_SDR_SDREPORT_BPLC');

			ROLLBACK;

			RAISE;
END;
