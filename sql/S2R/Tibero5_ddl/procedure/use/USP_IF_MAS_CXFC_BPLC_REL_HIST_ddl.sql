CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_CXFC_BPLC_REL_HIST
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_CXFC_BPLC_REL_HIST 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_CXFC_BPLC_REL_HIST
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_CXFC_BPLC_REL_HIST 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_CXFC_BPLC_REL_HIST
	SELECT    PETTXN.IF_MAS_CXFC_BPLC_REL_HIST_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, RPRSNTV_ID
			, APPLC_BEGIN_DE
			, APPLC_END_DE
			, ENTRPS_STTUS_CODE
			, SPCS_NO
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, OFF_REGIST_DT
			, PROCESS_YM_WEEK
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_CXFC_BPLC_REL_HIST;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_CXFC_BPLC_REL_HIST');

			ROLLBACK;

			RAISE;
END;
