CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SDREPORT_RFNRD_SHIPMNT
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_RFNRD_SHIPMNT 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SDREPORT_RFNRD_SHIPMNT
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_RFNRD_SHIPMNT 데이터 전체 적재
	INSERT INTO PETTXN.IF_SDR_SDREPORT_RFNRD_SHIPMNT
	SELECT    PETTXN.IF_SDR_SDREPORT_RFNRD_SHIPMNT_SEQ.NEXTVAL  AS IF_SEQ
            , CNTRWK_CMPNY_CODE
            , BIZRNO
            , STROLTPLC_NO
            , PRDUCT_CODE
            , PROCESS_YM_WEEK
            , DELNG_DE
            , BCNC_BIZRNO
            , BCNC_SIGUN_CODE
            , BCNC_BIZCND_CODE
            , DELNG_STLE_CODE
            , TAXXPT_SE_CODE
            , TRNSP_MN_CODE
            , SHIPMNT_QY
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
	FROM PETTXN.TB_SDR_SDREPORT_RFNRD_SHIPMNT;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_SDR_SDREPORT_RFNRD_SHIPMNT');

			ROLLBACK;

			RAISE;
END;
