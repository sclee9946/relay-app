CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_MVMN_SLE_EQPMN
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_MVMN_SLE_EQPMN 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_MVMN_SLE_EQPMN
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_MVMN_SLE_EQPMN 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_MVMN_SLE_EQPMN
	SELECT    PETTXN.IF_MAS_MVMN_SLE_EQPMN_SEQ.NEXTVAL  AS IF_SEQ
			, BPLC_ID
			, TRNSPRT_MN_CODE
			, EQPMN_SN
			, APPLC_BEGIN_DE
			, APPLC_END_DE
			, MVMN_SLE_EQPMN_STLE_CODE
			, MVMN_SLE_EQPMN_QY
			, MVMN_SLE_ATMB_NM
			, MVMN_SLE_VHCLE_NO
			, RM_CN
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, CAR_MNG_NO
			, PRDUCT_CODE_NO1
			, PRDUCT_CODE_NO2
			, MIX_LOAD_YN
			, LOAD_CNT
			, CUBE_VOL1
			, CUBE_VOL2
			, CUBE_VOL3
			, CUBE_VOL4
			, CUBE_VOL5
			, REFUEL_CNT
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_MVMN_SLE_EQPMN;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_MVMN_SLE_EQPMN');

			ROLLBACK;

			RAISE;
END;
