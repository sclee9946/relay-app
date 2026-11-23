CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_ROAD
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_ROAD 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_ROAD
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_ROAD 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_ROAD
	SELECT    PETTXN.IF_COM_ROAD_SEQ.NEXTVAL  AS IF_SEQ
			, ROAD_CODE
			, ROAD_NAME
			, ROAD_NAME_ENG
			, EUP_SEQ
			, SIDO_NAME
			, SIDO_NAME_ENG
			, SIGUN_NAME
			, SIGUN_NAME_ENG
			, EUP_NAME
			, EUP_NAME_ENG
			, EUP_FLAG
			, EUP_CODE
			, USING_YN
			, CHNG_REASON
			, CHNG_HIST
			, NOTI_DATE
			, CANCLE_DATE
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_ROAD;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_ROAD');

			ROLLBACK;

			RAISE;
END;
