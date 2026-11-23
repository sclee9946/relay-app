CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_STROLTPLC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_STROLTPLC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_STROLTPLC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_STROLTPLC 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_STROLTPLC
	SELECT    PETTXN.IF_MAS_STROLTPLC_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, STROLTPLC_NO
			, APPLC_BEGIN_DE
			, APPLC_END_DE
			, STROLTPLC_SE_CODE
			, STROLTPLC_NM
			, STROLTPLC_SIGUN_CODE
			, VIRTL_BIZRNO
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, DETAIL_ADRES
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_STROLTPLC;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_STROLTPLC');

			ROLLBACK;

			RAISE;
END;
