CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_CHMNGMT_META
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_CHMNGMT_META 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_CHMNGMT_META
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_CHMNGMT_META 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_CHMNGMT_META
	SELECT    PETTXN.IF_MAS_CHMNGMT_META_SEQ.NEXTVAL  AS IF_SEQ
            , SPNSHT_ID
            , TABLE_ID
            , COLUMN_ID
            , BEFORE_VALUE
            , AFTER_VALUE
            , OUTPT_AT
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , OFF_REGIST_DT
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_CHMNGMT_META;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_CHMNGMT_META');

			ROLLBACK;

			RAISE;
END;
