CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_SDR_BCNC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_SDR_BCNC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_SDR_BCNC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_SDR_BCNC 데이터 전체 적재
	INSERT INTO PETTXN.IF_SDR_BCNC
	SELECT    PETTXN.IF_SDR_BCNC_SEQ.NEXTVAL  AS IF_SEQ
			, BCNC_ID
			, BPLC_ID
			, BCNC_SE_CODE
			, BCNC_BPLC_ID
			, BCNC_NM
			, BCNC_SIGUN_CODE
			, BCNC_CNTRWK_CMPNY_CODE
			, BCNC_BIZCND_CODE
			, BCNC_INDUTY_CODE
			, BCNC_BIZRNO
			, BCNC_RPRSNTV_NM
			, BCNC_BULD_MANAGE_NO
			, BCNC_DETAIL_ADRES
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, REPRSNT_TELNO
			, USE_AT
			, CBPLC_NO
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_SDR_BCNC;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_SDR_BCNC');

			ROLLBACK;

			RAISE;
END;
