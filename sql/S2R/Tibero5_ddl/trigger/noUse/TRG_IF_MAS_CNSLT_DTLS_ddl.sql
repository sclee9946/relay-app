-- [IF/연계 상담내역관리] 트리거 생성
CREATE OR REPLACE TRIGGER PETTXN.TRG_IF_MAS_CNSLT_DTLS
AFTER INSERT OR UPDATE OR DELETE
ON PETTXN.TB_MAS_CNSLT_DTLS
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		INSERT INTO PETTXN.IF_MAS_CNSLT_DTLS (
			  IF_SEQ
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
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CNSLT_DTLS_SEQ.NEXTVAL
            , :NEW.CNSLT_ID
            , :NEW.ESNTL_ID
            , :NEW.PROCESS_YM_WEEK
            , :NEW.CLOS_SE_CODE
            , :NEW.FRST_CNSLT_DT
            , :NEW.LAST_CNSLT_DT
            , :NEW.BPLC_ID
            , :NEW.TELNO
            , :NEW.BIZRNO
            , :NEW.TRSMRCV_IO
            , :NEW.INQRY_SE_CODE
            , :NEW.INQRY_DTLS
            , :NEW.UPDEPT_TKREQ_YN
            , :NEW.CNSLTRSLT1
            , :NEW.CNSLTRSLT2
            , :NEW.ESNTL2_ID
            , :NEW.STTUS_SE_CODE
            , :NEW.CALLRCV_YN
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.TMPR_MAPPING_YN
            , :NEW.BPLC_SE
            , :NEW.TCHNLGY_SPORT
			, 'I'
		);
	ELSIF UPDATING THEN
		INSERT INTO PETTXN.IF_MAS_CNSLT_DTLS (
			  IF_SEQ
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
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CNSLT_DTLS_SEQ.NEXTVAL
            , :NEW.CNSLT_ID
            , :NEW.ESNTL_ID
            , :NEW.PROCESS_YM_WEEK
            , :NEW.CLOS_SE_CODE
            , :NEW.FRST_CNSLT_DT
            , :NEW.LAST_CNSLT_DT
            , :NEW.BPLC_ID
            , :NEW.TELNO
            , :NEW.BIZRNO
            , :NEW.TRSMRCV_IO
            , :NEW.INQRY_SE_CODE
            , :NEW.INQRY_DTLS
            , :NEW.UPDEPT_TKREQ_YN
            , :NEW.CNSLTRSLT1
            , :NEW.CNSLTRSLT2
            , :NEW.ESNTL2_ID
            , :NEW.STTUS_SE_CODE
            , :NEW.CALLRCV_YN
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.TMPR_MAPPING_YN
            , :NEW.BPLC_SE
            , :NEW.TCHNLGY_SPORT
			, 'U'
		);
	ELSIF DELETING THEN
		INSERT INTO PETTXN.IF_MAS_CNSLT_DTLS (
			  IF_SEQ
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
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CNSLT_DTLS_SEQ.NEXTVAL
            , :OLD.CNSLT_ID
            , :OLD.ESNTL_ID
            , :OLD.PROCESS_YM_WEEK
            , :OLD.CLOS_SE_CODE
            , :OLD.FRST_CNSLT_DT
            , :OLD.LAST_CNSLT_DT
            , :OLD.BPLC_ID
            , :OLD.TELNO
            , :OLD.BIZRNO
            , :OLD.TRSMRCV_IO
            , :OLD.INQRY_SE_CODE
            , :OLD.INQRY_DTLS
            , :OLD.UPDEPT_TKREQ_YN
            , :OLD.CNSLTRSLT1
            , :OLD.CNSLTRSLT2
            , :OLD.ESNTL2_ID
            , :OLD.STTUS_SE_CODE
            , :OLD.CALLRCV_YN
            , :OLD.REGISTER_ID
            , :OLD.REGIST_DT
            , :OLD.REGIST_IP
            , :OLD.UPDUSR_ID
            , :OLD.UPDT_DT
            , :OLD.UPDT_IP
            , :OLD.TMPR_MAPPING_YN
            , :OLD.BPLC_SE
            , :OLD.TCHNLGY_SPORT
			, 'D'
		);
	END IF;

EXCEPTION
	WHEN OTHERS THEN
		RAISE_APPLICATION_ERROR(-20005, SQLERRM);
END;