CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_FACILITY_DANGER_STORE
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_FACILITY_DANGER_STORE 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_FACILITY_DANGER_STORE
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETRWTXN.TB_MAS_FACILITY_DANGER_STORE 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_FACILITY_DANGER_STORE
	SELECT    PETTXN.IF_MAS_FACILITY_DANGER_STORE_SEQ.NEXTVAL  AS IF_SEQ
            , JURISDICTION_HQ
            , CMPNM
            , ADRES_SIDO
            , ADRES_SIGUN
            , ADRES_DETAIL
            , RPRSNTV_BIZRNO1
            , RPRSNTV_BIZRNO2
            , RPRSNTV_BIZRNO3
            , RPRSNTV_NM
            , DANGER_STORE_KND
            , COMPET_NO
            , PETRLUM_KND
            , PRDUCT_NM
            , CHEMICALS_NM
            , PERM_QY_STR
            , PERM_QY
            , MVMN_SLE_VHCLE_NO
            , BPLC_ID
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , SUCCESS_YN
            , ERROR_MESSAGE
            , MFDS_NO
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETRWTXN.TB_MAS_FACILITY_DANGER_STORE;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_FACILITY_DANGER_STORE');

			ROLLBACK;

			RAISE;
END;
