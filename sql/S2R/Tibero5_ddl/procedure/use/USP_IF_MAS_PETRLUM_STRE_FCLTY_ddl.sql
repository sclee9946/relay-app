CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_PETRLUM_STRE_FCLTY
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_PETRLUM_STRE_FCLTY 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_PETRLUM_STRE_FCLTY
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_PETRLUM_STRE_FCLTY 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_PETRLUM_STRE_FCLTY
	SELECT    PETTXN.IF_MAS_PETRLUM_STRE_FCLTY_SEQ.NEXTVAL  AS IF_SEQ
            , BPLC_ID
            , APPLC_BEGIN_DE
            , APPLC_END_DE
            , STORGE_BULD_MANAGE_NO
            , STORGE_DETAIL_ADRES
            , STORGE_TELNO
            , CSTDY_PETRLUM_KND_CODE
            , FCTRY_ISE_FCLTY_AT
            , SCALE_VALUE
            , HOLD_STLE_CODE
            , STRWRK_PREARNGE_DE
            , COMPET_PREARNGE_DE
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , OFF_REGIST_DT
            , PERM_NO
            , REGSITER_YN
            , STGK_NO
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_PETRLUM_STRE_FCLTY;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_PETRLUM_STRE_FCLTY');

			ROLLBACK;

			RAISE;
END;
