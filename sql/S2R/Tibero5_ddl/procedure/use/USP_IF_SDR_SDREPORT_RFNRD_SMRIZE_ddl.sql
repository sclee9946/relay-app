CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SDREPORT_RFNRD_SMRIZE
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_RFNRD_SMRIZE 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SDREPORT_RFNRD_SMRIZE
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_RFNRD_SMRIZE 데이터 전체 적재
	INSERT INTO PETTXN.IF_SDR_SDREPORT_RFNRD_SMRIZE
	SELECT    PETTXN.IF_SDR_SDREPORT_RFNRD_SMRIZE_SEQ.NEXTVAL   AS IF_SEQ
            , CNTRWK_CMPNY_CODE
            , BIZRNO
            , STROLTPLC_NO
            , PRDUCT_CODE
            , PROCESS_YM_WEEK
            , BTMNT_INVNTRY_QY
            , RCIV_QY
            , PRDCTN_QY
            , PRDUCT_ACCTO_MVMN_QY
            , MVMN_PRDUCT_QY
            , REFINE_INPT_QY
            , SHIPMNT_QY
            , REFINE_FUEL_QY
            , SELF_USE_QY
            , ENMT_INVNTRY_QY
            , UNIT_CODE
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , 'I'                                               AS FLAG
            , SYSDATE - 1                                       AS OCCRNC_DT
            , 'N'                                               AS SUCCESS_YN
	FROM PETTXN.TB_SDR_SDREPORT_RFNRD_SMRIZE;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_SDR_SDREPORT_RFNRD_SMRIZE');

			ROLLBACK;

			RAISE;
END;
