CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_ROAD_INFO
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_ROAD_INFO 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_ROAD_INFO
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_ROAD_INFO 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_ROAD_INFO
	SELECT    PETTXN.IF_COM_ROAD_INFO_SEQ.NEXTVAL  AS IF_SEQ
			, NUM
			, DONG_CODE
			, DONG_NAME
			, ZIPCODE
			, ZIPCODE_NO
			, DEST_NAME
			, BLDG_NAME
			, SIGUN_BLDG_NAME
			, APT_YN
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_ROAD_INFO;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_ROAD_INFO');

			ROLLBACK;

			RAISE;
END;
