CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_USER_PASSWD_CHGHST
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_USER_PASSWD_CHGHST 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_USER_PASSWD_CHGHST
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_USER_PASSWD_CHGHST 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_USER_PASSWD_CHGHST
	SELECT    PETTXN.IF_COM_USER_PASSWD_CHGHST_SEQ.NEXTVAL  AS IF_SEQ
            , ESNTL_ID
            , PASSWD
            , BEGIN_DT
            , END_DT
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_USER_PASSWD_CHGHST;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_USER_PASSWD_CHGHST');

			ROLLBACK;

			RAISE;
END;
