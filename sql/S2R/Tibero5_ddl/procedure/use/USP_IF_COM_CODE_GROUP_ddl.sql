CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_CODE_GROUP
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_CODE_GROUP 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_CODE_GROUP
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_CODE_GROUP 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_CODE_GROUP
	SELECT    PETTXN.IF_COM_CODE_GROUP_SEQ.NEXTVAL  AS IF_SEQ
			, GROUP_CODE_ID
			, GROUP_CODE_NM
			, USE_AT
			, GROUP_CODE_DC
			, GROUP_CODE_SE_DC
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_CODE_GROUP;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_CODE_GROUP');

			ROLLBACK;

			RAISE;
END;
