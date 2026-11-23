-- [IF/연계 상담내역사업장] 트리거 생성
CREATE OR REPLACE TRIGGER PETTXN.TRG_IF_MAS_CNSLT_BPLC
AFTER INSERT OR UPDATE OR DELETE
ON PETTXN.TB_MAS_CNSLT_BPLC
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		INSERT INTO PETTXN.IF_MAS_CNSLT_BPLC (
			  IF_SEQ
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
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CNSLT_BPLC_SEQ.NEXTVAL
            , :NEW.BPLC_ID
            , :NEW.TELNO
            , :NEW.CMPNM
            , :NEW.RPRSNTV_ID
            , :NEW.RPRSNTV_NM
            , :NEW.BIZRNO
            , :NEW.SIGUN_CODE
            , :NEW.MBTLNUM
            , :NEW.FXNUM
            , :NEW.BLCLST_YN
            , :NEW.BKMK_YN
            , :NEW.TMPR_YN
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.TMPR_MAPPING_YN
			, 'I'
		);
	ELSIF UPDATING THEN
		INSERT INTO PETTXN.IF_MAS_CNSLT_BPLC (
			  IF_SEQ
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
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CNSLT_BPLC_SEQ.NEXTVAL
            , :NEW.BPLC_ID
            , :NEW.TELNO
            , :NEW.CMPNM
            , :NEW.RPRSNTV_ID
            , :NEW.RPRSNTV_NM
            , :NEW.BIZRNO
            , :NEW.SIGUN_CODE
            , :NEW.MBTLNUM
            , :NEW.FXNUM
            , :NEW.BLCLST_YN
            , :NEW.BKMK_YN
            , :NEW.TMPR_YN
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.TMPR_MAPPING_YN
			, 'U'
		);
	ELSIF DELETING THEN
		INSERT INTO PETTXN.IF_MAS_CNSLT_BPLC (
			  IF_SEQ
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
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CNSLT_BPLC_SEQ.NEXTVAL
            , :OLD.BPLC_ID
            , :OLD.TELNO
            , :OLD.CMPNM
            , :OLD.RPRSNTV_ID
            , :OLD.RPRSNTV_NM
            , :OLD.BIZRNO
            , :OLD.SIGUN_CODE
            , :OLD.MBTLNUM
            , :OLD.FXNUM
            , :OLD.BLCLST_YN
            , :OLD.BKMK_YN
            , :OLD.TMPR_YN
            , :OLD.REGISTER_ID
            , :OLD.REGIST_DT
            , :OLD.REGIST_IP
            , :OLD.UPDUSR_ID
            , :OLD.UPDT_DT
            , :OLD.UPDT_IP
            , :OLD.TMPR_MAPPING_YN
			, 'D'
		);
	END IF;

EXCEPTION
	WHEN OTHERS THEN
		RAISE_APPLICATION_ERROR(-20005, SQLERRM);
END;