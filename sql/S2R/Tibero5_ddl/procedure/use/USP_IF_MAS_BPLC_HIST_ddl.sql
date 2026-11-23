CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_BPLC_HIST
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_BPLC_HIST 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_BPLC_HIST
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_BPLC_HIST 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_BPLC_HIST
	SELECT    PETTXN.IF_MAS_BPLC_HIST_SEQ.NEXTVAL  AS IF_SEQ
            , BPLC_ID
            , RPRSNTV_ID
            , CMPNY_SE_CODE
            , REGIST_STTEMNT_SE_CODE
            , CMPNM
            , SIGUN_CODE
            , BULD_MANAGE_NO
            , DETAIL_ADRES
            , POLE_SE_CODE
            , SELF_AT
            , IMPORT_STLE_CODE
            , BIZCND_CODE
            , INDUTY_CODE
            , BSNS_BEGIN_DE
            , BSNS_BEGIN_PREARNGE_DE
            , BSNS_REGIST_NO
            , BSNS_REGIST_DE
            , BSNS_STTEMNT_NO
            , BSNS_STTEMNT_DE
            , REPRSNT_TELNO
            , REPRSNT_FXNUM
            , ATCHMNFL_ID
            , HMPG_URL
            , GRAD_CODE
            , MNGMT_STLE_SE_CODE
            , BSN_STLE_CODE
            , HEDOFC_AT
            , CAPL_AMT
            , EMPLY_CO
            , EMPLY_STTUS_CN
            , PLOT_AR_VALUE
            , SUPLY_BSSH_CO
            , QLITY_GRNTY_AGREM_AT
            , QLITY_GRNTY_AGREM_NO
            , QLITY_GRNTY_AGREM_BEGIN_DE
            , QLITY_GRNTY_AGREM_END_DE
            , RL_CNSMR_SVNT_USE_PROOF_AT
            , OPINET_ID
            , MBR_ID
            , CNTRWK_CMPNY_CODE
            , ADMINIST_RCEPT_NO
            , ADMINIST_RCEPT_DE
            , KPTR_PROCESS_DE
            , JRSD_MIRYFC_PROCESS_DE
            , REAL_EXAMIN_DE
            , CMPT_REPORT_SBSCRB_AT
            , CMPT_REPORT_MTH_CODE
            , CNSMR_REPORT_TRGET_SE_CODE
            , ETC_SE_CODE
            , MAIN_PRODUCT_NM
            , LAST_ENTRY_PREARNGE_DE
            , ASOC_SBSCRB_AT
            , ASOC_RELATE_STTUS_CN
            , OFLDC_ID
            , PIPNG_ORGINL_ID
            , PIPNG_IMAGE_ID
            , ETC_FCLTY_IMAGE_ID
            , ETC_CN
            , CBPLC_NO
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , TAX_FR_YN
            , TAX_FR_TYPE
            , BSNS_BEGIN_DE_FIRST
            , STROLTPLC_NO
            , STROLTPLC_CODE
            , REPRSNT_USER_ID
            , MAIN_YN
            , BIGO
            , EV_YN
            , OIL_PIPE_YN
            , SELF_GAS_YN
            , OIL_PIPE_UNIT
            , BYPRD_PRODUCT_QY
            , PROCESS_YM_WEEK
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_BPLC_HIST;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_BPLC_HIST');

			ROLLBACK;

			RAISE;
END;
