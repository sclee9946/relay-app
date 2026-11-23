CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_PRDCTN_PTRLMKND
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_PRDCTN_PTRLMKND 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_PRDCTN_PTRLMKND
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_PRDCTN_PTRLMKND 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_PRDCTN_PTRLMKND
	SELECT    PETTXN.IF_MAS_PRDCTN_PTRLMKND_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, PRDUCT_CODE
			, APPLC_BEGIN_DE
			, APPLC_END_DE
			, PRDCTN_ABLTY_CPCTY
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_PRDCTN_PTRLMKND;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_PRDCTN_PTRLMKND');

			ROLLBACK;

			RAISE;
END;
