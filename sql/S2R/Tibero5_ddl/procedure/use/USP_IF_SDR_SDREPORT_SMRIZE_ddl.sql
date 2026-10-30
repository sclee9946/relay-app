CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SDREPORT_SMRIZE
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 최근 3개월(12주) 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_SMRIZE 데이터 최근 3개월(12주) 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SDREPORT_SMRIZE
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_SMRIZE 데이터 최근 3개월(12주) 적재
	INSERT INTO PETTXN.IF_SDR_SDREPORT_SMRIZE
	SELECT    PETTXN.IF_SDR_SDREPORT_SMRIZE_SEQ.NEXTVAL AS IF_SEQ
            , T.*
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
    FROM  ( SELECT    BPLC_ID
                    , PRDUCT_CODE
                    , PROCESS_YM_WEEK
                    , CLOS_SE_CODE
                    , REPORT_PROGRS_STTUS_CODE
                    , REPORT_STLE_CODE
                    , BIZCND_CODE
                    , INDUTY_CODE
                    , SIGUN_CODE
                    , STROLTPLC_NO
                    , CNTRWK_CMPNY_CODE
                    , BIZRNO
                    , UNIT_CODE
                    , RCIV_QY
                    , SHIPMNT_QY
                    , IRDS_QY
                    , PRDCTN_QY
                    , SVNT_PRDCTN_QY
                    , SVNT_EXCL_PRDCTN_QY
                    , PRDUCT_ACCTO_MVMN_QY
                    , MVMN_PRDUCT_QY
                    , REFINE_INPT_QY
                    , REFINE_FUEL_QY
                    , SELF_USE_QY
                    , BTMNT_INVNTRY_QY
                    , ENMT_INVNTRY_QY
                    , REGISTER_ID
                    , REGIST_DT
                    , REGIST_IP
                    , UPDUSR_ID
                    , UPDT_DT
                    , UPDT_IP
            FROM PETTXN.TB_SDR_SDREPORT_SMRIZE
            WHERE 1 = 1
              AND CLOS_SE_CODE = '1'
              AND PROCESS_YM_WEEK BETWEEN TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM')AND TO_CHAR(SYSDATE, 'YYYYMM')
            UNION ALL
            SELECT    BPLC_ID
                    , PRDUCT_CODE
                    , PROCESS_YM_WEEK
                    , CLOS_SE_CODE
                    , REPORT_PROGRS_STTUS_CODE
                    , REPORT_STLE_CODE
                    , BIZCND_CODE
                    , INDUTY_CODE
                    , SIGUN_CODE
                    , STROLTPLC_NO
                    , CNTRWK_CMPNY_CODE
                    , BIZRNO
                    , UNIT_CODE
                    , RCIV_QY
                    , SHIPMNT_QY
                    , IRDS_QY
                    , PRDCTN_QY
                    , SVNT_PRDCTN_QY
                    , SVNT_EXCL_PRDCTN_QY
                    , PRDUCT_ACCTO_MVMN_QY
                    , MVMN_PRDUCT_QY
                    , REFINE_INPT_QY
                    , REFINE_FUEL_QY
                    , SELF_USE_QY
                    , BTMNT_INVNTRY_QY
                    , ENMT_INVNTRY_QY
                    , REGISTER_ID
                    , REGIST_DT
                    , REGIST_IP
                    , UPDUSR_ID
                    , UPDT_DT
                    , UPDT_IP
            FROM PETTXN.TB_SDR_SDREPORT_SMRIZE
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
			USP_SMS_SEND('USP_IF_SDR_SDREPORT_SMRIZE');

			ROLLBACK;

			RAISE;
END;
