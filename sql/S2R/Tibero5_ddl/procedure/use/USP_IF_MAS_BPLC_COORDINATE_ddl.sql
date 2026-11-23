CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_BPLC_COORDINATE
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_BPLC_COORDINATE 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_BPLC_COORDINATE
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_BPLC_COORDINATE 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_BPLC_COORDINATE
	SELECT    PETTXN.IF_MAS_BPLC_COORDINATE_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, LATITUDE
			, LONGITUDE
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETRWTXN.TB_MAS_BPLC_COORDINATE;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_BPLC_COORDINATE');

			ROLLBACK;

			RAISE;
END;
