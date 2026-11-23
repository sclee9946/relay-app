CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_CNSLT_BPLC
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_CNSLT_BPLC 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_CNSLT_BPLC
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_CNSLT_BPLC 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_CNSLT_BPLC
	SELECT    PETTXN.IF_MAS_CNSLT_BPLC_SEQ.NEXTVAL  AS IF_SEQ
            , BPLC_ID
            , TELNO
            , CMPNM
            , RPRSNTV_ID
            , RPRSNTV_NM
            , BIZRNO
            , SIGUN_CODE
            , MBTLNUM
            , FXNUM
            , BLCLST_YN
            , BKMK_YN
            , TMPR_YN
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , TMPR_MAPPING_YN
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_CNSLT_BPLC;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_CNSLT_BPLC');

			ROLLBACK;

			RAISE;
END;
