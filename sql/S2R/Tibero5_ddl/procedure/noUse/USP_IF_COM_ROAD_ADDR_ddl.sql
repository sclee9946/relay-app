CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_ROAD_ADDR
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_ROAD_ADDR 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_ROAD_ADDR
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_ROAD_ADDR 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_ROAD_ADDR
	SELECT    PETTXN.IF_COM_ROAD_ADDR_SEQ.NEXTVAL  AS IF_SEQ
			, NUM
			, ROAD_CODE
			, EUP_SEQ
			, BASE_YN
			, BLDG_NO1
			, BLDG_NO2
			, BASIC_AREA_NO
			, CHNG_REASON_CODE
			, NOTI_DATE
			, PRE_ROAD_NAME
			, DTL_ADDR_YN
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_ROAD_ADDR;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_ROAD_ADDR');

			ROLLBACK;

			RAISE;
END;
