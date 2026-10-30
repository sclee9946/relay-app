CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SDREPORT_SHIPMNT
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 최근 3개월(12주) 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_SHIPMNT 데이터 최근 3개월(12주) 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SDREPORT_SHIPMNT
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_SHIPMNT 데이터 최근 3개월(12주) 적재
	INSERT INTO PETTXN.IF_SDR_SDREPORT_SHIPMNT
	SELECT    PETTXN.IF_SDR_SDREPORT_SHIPMNT_SEQ.NEXTVAL    AS IF_SEQ
            , T.*
            , 'I'                                           AS FLAG
            , SYSDATE - 1                                   AS OCCRNC_DT
            , 'N'                                           AS SUCCESS_YN
    FROM  ( SELECT    BPLC_ID
                    , PRDUCT_CODE
                    , PROCESS_YM_WEEK
                    , CLOS_SE_CODE
                    , SHIPMNT_SE_CODE
                    , SHIPMNT_SN
                    , BCNC_ID
                    , BCNC_NM
                    , BCNC_SIGUN_CODE
                    , BCNC_CNTRWK_CMPNY_CODE
                    , BCNC_BIZCND_CODE
                    , BCNC_INDUTY_CODE
                    , BCNC_BIZRNO
                    , BCNC_RPRSNTV_NM
                    , BCNC_BULD_MANAGE_NO
                    , BCNC_DETAIL_ADRES
                    , DELNG_DE
                    , DELNG_STLE_CODE
                    , TAXXPT_SE_CODE
                    , TRNSP_MN_CODE
                    , VHCLE_CODE
                    , SHIPMNT_QY
                    , SLE_CMPNY_CTTPC
                    , PRPOS
                    , REGISTER_ID
                    , REGIST_DT
                    , REGIST_IP
                    , UPDUSR_ID
                    , UPDT_DT
                    , UPDT_IP
                    , STROLTPLC_NO
            FROM PETTXN.TB_SDR_SDREPORT_SHIPMNT
            WHERE 1 = 1
              AND CLOS_SE_CODE = '1'
              AND PROCESS_YM_WEEK BETWEEN TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM')AND TO_CHAR(SYSDATE, 'YYYYMM')
            UNION ALL
            SELECT    BPLC_ID
                    , PRDUCT_CODE
                    , PROCESS_YM_WEEK
                    , CLOS_SE_CODE
                    , SHIPMNT_SE_CODE
                    , SHIPMNT_SN
                    , BCNC_ID
                    , BCNC_NM
                    , BCNC_SIGUN_CODE
                    , BCNC_CNTRWK_CMPNY_CODE
                    , BCNC_BIZCND_CODE
                    , BCNC_INDUTY_CODE
                    , BCNC_BIZRNO
                    , BCNC_RPRSNTV_NM
                    , BCNC_BULD_MANAGE_NO
                    , BCNC_DETAIL_ADRES
                    , DELNG_DE
                    , DELNG_STLE_CODE
                    , TAXXPT_SE_CODE
                    , TRNSP_MN_CODE
                    , VHCLE_CODE
                    , SHIPMNT_QY
                    , SLE_CMPNY_CTTPC
                    , PRPOS
                    , REGISTER_ID
                    , REGIST_DT
                    , REGIST_IP
                    , UPDUSR_ID
                    , UPDT_DT
                    , UPDT_IP
                    , STROLTPLC_NO
            FROM PETTXN.TB_SDR_SDREPORT_SHIPMNT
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
			USP_SMS_SEND('USP_IF_SDR_SDREPORT_SHIPMNT');

			ROLLBACK;

			RAISE;
END;
