CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_MOVECAR_BPLC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_MOVECAR_BPLC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_MOVECAR_BPLC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_MOVECAR_BPLC 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_MOVECAR_BPLC
	SELECT    PETTXN.IF_MAS_MOVECAR_BPLC_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, RPRSNTV_ID
			, STAYGUBUN
			, MOVEGUBUN
			, CAPACITY_CODE
			, CARNUMBER
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_MOVECAR_BPLC;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_MOVECAR_BPLC');

			ROLLBACK;

			RAISE;
END;
