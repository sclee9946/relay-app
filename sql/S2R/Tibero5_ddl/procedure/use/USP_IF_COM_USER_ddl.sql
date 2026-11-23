CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_COM_USER
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_COM_USER 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_COM_USER
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_COM_USER 데이터 전체 적재
	INSERT INTO PETTXN.IF_COM_USER
	SELECT    PETTXN.IF_COM_USER_SEQ.NEXTVAL  AS IF_SEQ
			, ESNTL_ID
			, GROUP_ID
			, ORGNZT_ID
			, PSTINST_CODE
			, PSTINST_DEPT_NM
			, CLSF_NM
			, USER_ID
			, USER_NM
			, USER_SE_CODE
			, PASSWD
			, PASSWD_ERROR_CNT
			, ZIP_CODE
			, BASS_ADRES
			, DETAIL_ADRES
			, AREA_NO
			, TELNO_MIDDLE
			, TELNO_END
			, FXNUM
			, MBTLNUM
			, EMAIL_ADRES
			, CRTFC_DN
			, CRTFC_END_DT
			, INDVDL_INFO_COLCT_AGRE_YN
			, MOBLPHON_RECPTN_AGRE_YN
			, INFO_PROVD_AGRE_YN
			, EMAIL_RECPTN_AGRE_YN
			, USER_STTUS_CODE
			, USER_STTUS_DT
			, LOGIN_LOCK_YN
			, CONECT_DT
			, REGISTER_ID
			, REGIST_DT
			, REGIST_IP
			, UPDUSR_ID
			, UPDT_DT
			, UPDT_IP
			, FXNUM_RECPTN_AGRE_YN
			, REPRSNT_USER_ID_YN
			, CERT_NO
			, CERT_YN
			, PRVC_UTLZ_AGRE_YN
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_COM_USER;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_COM_USER');

			ROLLBACK;

			RAISE;
END;
