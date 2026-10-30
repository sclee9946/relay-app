CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_FACILITY_KTC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_FACILITY_KTC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_FACILITY_KTC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETRWTXN.TB_MAS_FACILITY_KTC 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_FACILITY_KTC
	SELECT    PETTXN.IF_MAS_FACILITY_KTC_SEQ.NEXTVAL  AS IF_SEQ
            , CMPNM
            , BIZRNO
            , DETAIL_ADRES
            , BULD_CMP
            , VESS_NO
            , KTC_END_DE
            , KTC_YEAR
            , KTC_MONTH
            , TEL_NO
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETRWTXN.TB_MAS_FACILITY_KTC;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_FACILITY_KTC');

			ROLLBACK;

			RAISE;
END;
