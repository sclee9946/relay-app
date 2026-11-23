CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_CXFC_CHGHST
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_CXFC_CHGHST 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_CXFC_CHGHST
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_CXFC_CHGHST 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_CXFC_CHGHST
	SELECT    PETTXN.IF_MAS_CXFC_CHGHST_SEQ.NEXTVAL  AS IF_SEQ
			, RPRSNTV_ID
			, SPNSHT_ID
			, RPRSNTV_NM
			, BIZRNO
			, JURIRNO
			, RPRSNTV_BRTHDY
			, RPRSNTV_BDIGT_IHIDNUM
			, RPRSNTV_SEXDSTN_SE_CODE
			, RPRSNTV_ADRES_BULD_MANAGE_NO
			, RPRSNTV_DETAIL_ADRES
			, RPRSNTV_TELNO
			, BSNM_REGIST_DE
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_CXFC_CHGHST;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_CXFC_CHGHST');

			ROLLBACK;

			RAISE;
END;
