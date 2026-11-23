CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_CODE
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_CODE 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_CODE
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_CODE 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_CODE
	SELECT    PETTXN.IF_COM_CODE_SEQ.NEXTVAL  AS IF_SEQ
			, GROUP_CODE_ID
			, CODE_ID
			, CODE_NM
			, CODE_SN
			, CODE_DC
			, CODE_SE_CODE1
			, CODE_SE_CODE2
			, CODE_SE_CODE3
			, CODE_SE_CODE4
			, CODE_SE_CODE5
			, CODE_SE_CODE6
			, USE_AT
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_CODE;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_CODE');

			ROLLBACK;

			RAISE;
END;
