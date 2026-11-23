CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_TXN_WORK_MNG
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_TXN_WORK_MNG 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_TXN_WORK_MNG
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_TXN_WORK_MNG 데이터 전체 적재
	INSERT INTO PETTXN.IF_TXN_WORK_MNG
	SELECT    PETTXN.IF_TXN_WORK_MNG_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, PROCESS_YM_WEEK
			, PRDUCT_CODE
			, SIGUN
			, PROCESS_YM_WEEK_START
			, PROCESS_YM_WEEK_END
			, BIGO
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, RPRSNTV_NM
			, BIZRNO
			, CMPNM
			, ADDR
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_TXN_WORK_MNG;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_TXN_WORK_MNG');

			ROLLBACK;

			RAISE;
END;
