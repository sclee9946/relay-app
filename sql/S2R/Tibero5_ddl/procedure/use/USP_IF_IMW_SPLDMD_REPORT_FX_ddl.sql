CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_IMW_SPLDMD_REPORT_FX
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_IMW_SPLDMD_REPORT_FX 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_IMW_SPLDMD_REPORT_FX
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_IMW_SPLDMD_REPORT_FX 데이터 전체 적재
	INSERT INTO PETTXN.IF_IMW_SPLDMD_REPORT_FX
	SELECT    PETTXN.IF_IMW_SPLDMD_REPORT_FX_SEQ.NEXTVAL  AS IF_SEQ
			, REPORT_TME_ID
			, REPORT_YEAR
			, REPORT_MT
			, REPORT_WKNO
			, REPORT_WKNO_USE_AT
			, REPORT_PD_BEGIN_DAY
			, REPORT_PD_END_DAY
			, SPLDMD_REPORT_CLOS_DAY
			, SPLDMD_REPORT_LAST_CLOS_DAY
			, REGISTER_ID
			, REGIST_DATE
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DATE
			, UPDT_IP
			, SPLDMD_REPORT_MTCLOS_DAY
			, SPLDMD_REPORT_MTCLOS_DAY_EX
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETIMW.TB_IMW_SPLDMD_REPORT_FX;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_IMW_SPLDMD_REPORT_FX');

			ROLLBACK;

			RAISE;
END;
