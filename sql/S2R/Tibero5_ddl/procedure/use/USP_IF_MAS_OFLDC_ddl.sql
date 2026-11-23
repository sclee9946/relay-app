CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_OFLDC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_OFLDC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_OFLDC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_OFLDC 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_OFLDC
	SELECT    PETTXN.IF_MAS_OFLDC_SEQ.NEXTVAL  AS IF_SEQ
			, COMPT_YN
			, PROCESS_DE
			, STTUS_GRN_M
			, STTUS_GRN_S
			, APPLC_BEGIN_DE
			, DOC_IDX
			, DOC_NO
			, DEPT_ID
			, SIGUN
			, UPTAE_M
			, UPTAE_S
			, BPLC_ID
			, CMPNM_BF
			, CMPNM_AF
			, RPRSNTV_NM_BF
			, RPRSNTV_NM_AF
			, BIZRNO_BF
			, BIZRNO_AF
			, ADDR_BF
			, ADDR_AF
			, FCLTY_BF
			, FCLTY_AF
			, NO_REPORT_WKNO
			, PARTCPNT
			, MBTLNUM
			, BIGO
			, ENTRPS_STTUS_BEGIN_DE
			, ENTRPS_STTUS_END_DE
			, APPLC_SCH_YN
			, CHARGER_NM
			, CHARGER_TALK_YN
			, CHARGER_MBTLNUM
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, TOT_FFLNG_AMT
			, TOT_BIZ
			, REPORT_WKNO
			, OFLDC_ID
			, STT_VLTN_CD
            , VLTN_YMD
            , DSPS_YMD
            , ARVT_MTGT_CD
            , LWS_ACSTN_CD
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_OFLDC;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_OFLDC');

			ROLLBACK;

			RAISE;
END;
