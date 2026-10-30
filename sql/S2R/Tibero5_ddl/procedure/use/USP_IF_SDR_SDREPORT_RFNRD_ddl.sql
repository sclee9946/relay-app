CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_SDREPORT_RFNRD
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_RFNRD 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_SDR_SDREPORT_RFNRD
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_SDREPORT_RFNRD 데이터 전체 적재
	INSERT INTO PETTXN.IF_SDR_SDREPORT_RFNRD
	SELECT    PETTXN.IF_SDR_SDREPORT_RFNRD_SEQ.NEXTVAL  AS IF_SEQ
            , PROCESS_YM_WEEK
            , CLOS_SE_CODE
            , REPORT_AT
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , FILE_ID
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_SDR_SDREPORT_RFNRD;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_SDR_SDREPORT_RFNRD');

			ROLLBACK;

			RAISE;
END;
