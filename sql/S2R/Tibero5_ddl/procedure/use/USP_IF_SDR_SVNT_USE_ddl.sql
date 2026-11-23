CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SVNT_USE
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SVNT_USE 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SVNT_USE
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SVNT_USE 데이터 전체 적재
	INSERT INTO PETTXN.IF_SDR_SVNT_USE
	SELECT    PETTXN.IF_SDR_SVNT_USE_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, PRDUCT_CODE
			, CLOS_SE_CODE
			, USE_SE_CODE
			, USE_SN
			, PROCESS_YM_WEEK
			, USE_QY
			, PRDCTN_PRDUCT_CODE
			, PRDCTN_QY
			, SVNT_MIXTR_RATE
			, PRPOS
			, DSUSE_SVNT_QY
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_SDR_SVNT_USE;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_SDR_SVNT_USE');

			ROLLBACK;

			RAISE;
END;
