CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_ROAD_JIBUN
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_ROAD_JIBUN 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_ROAD_JIBUN
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_ROAD_JIBUN 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_ROAD_JIBUN
	SELECT    PETTXN.IF_COM_ROAD_JIBUN_SEQ.NEXTVAL  AS IF_SEQ
			, NUM
			, DONG_CODE
			, SIDO_NAME
			, GUGUN_NAME
			, EUP_NAME
			, RI_NAME
			, SAN_YN
			, DELE_YN
			, JI_NO1
			, JI_NO2
			, SEQ
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_ROAD_JIBUN;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_ROAD_JIBUN');

			ROLLBACK;

			RAISE;
END;
