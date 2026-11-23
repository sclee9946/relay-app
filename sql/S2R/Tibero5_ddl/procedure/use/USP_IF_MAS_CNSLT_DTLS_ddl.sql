CREATE OR REPLACE PROCEDURE PETTXN.USP_IF_MAS_CNSLT_DTLS
IS
/*-----------------------------------------------------------------------------
제  목 : 매일 데이터 전체 적재
내  용 : 매일 오전 0시 PETTXN.TB_MAS_CNSLT_DTLS 데이터 전체 적재
사용법 : EXEC PETTXN.USP_IF_MAS_CNSLT_DTLS
------------------------------------------------------------------------------*/

BEGIN
	-- 매일 오전 0시 PETTXN.TB_MAS_CNSLT_DTLS 데이터 전체 적재
	INSERT INTO PETTXN.IF_MAS_CNSLT_DTLS
	SELECT    PETTXN.IF_MAS_CNSLT_DTLS_SEQ.NEXTVAL  AS IF_SEQ
            , CNSLT_ID
            , ESNTL_ID
            , PROCESS_YM_WEEK
            , CLOS_SE_CODE
            , FRST_CNSLT_DT
            , LAST_CNSLT_DT
            , BPLC_ID
            , TELNO
            , BIZRNO
            , TRSMRCV_IO
            , INQRY_SE_CODE
            , INQRY_DTLS
            , UPDEPT_TKREQ_YN
            , CNSLTRSLT1
            , CNSLTRSLT2
            , ESNTL2_ID
            , STTUS_SE_CODE
            , CALLRCV_YN
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , TMPR_MAPPING_YN
            , BPLC_SE
            , TCHNLGY_SPORT
            , 'I'                                       AS FLAG
            , SYSDATE - 1                               AS OCCRNC_DT
            , 'N'                                       AS SUCCESS_YN
	FROM PETTXN.TB_MAS_CNSLT_DTLS;

	COMMIT;

	EXCEPTION
		WHEN OTHERS THEN
			-- 에러 발생 시, SMS 발송
			USP_SMS_SEND('USP_IF_MAS_CNSLT_DTLS');

			ROLLBACK;

			RAISE;
END;
