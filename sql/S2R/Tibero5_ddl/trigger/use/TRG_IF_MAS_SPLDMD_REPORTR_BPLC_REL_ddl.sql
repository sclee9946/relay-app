-- [IF/연계 수급보고자_사업장_관계] 트리거 생성
CREATE OR REPLACE TRIGGER PETTXN.TRG_IF_MAS_SPLDMD_REPORTR_BPLC_REL
AFTER INSERT OR UPDATE OR DELETE
ON PETTXN.TB_MAS_SPLDMD_REPORTR_BPLC_REL
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		INSERT INTO PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL (
			  IF_SEQ
            , USER_ID
            , BPLC_ID
            , APPLC_BEGIN_DE
            , APPLC_END_DE
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , RPRSNTV_ID
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL_SEQ.NEXTVAL
            , :NEW.USER_ID
            , :NEW.BPLC_ID
            , :NEW.APPLC_BEGIN_DE
            , :NEW.APPLC_END_DE
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.RPRSNTV_ID
			, 'I'
		);
	ELSIF UPDATING THEN
		INSERT INTO PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL (
			  IF_SEQ
            , USER_ID
            , BPLC_ID
            , APPLC_BEGIN_DE
            , APPLC_END_DE
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , RPRSNTV_ID
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL_SEQ.NEXTVAL
            , :NEW.USER_ID
            , :NEW.BPLC_ID
            , :NEW.APPLC_BEGIN_DE
            , :NEW.APPLC_END_DE
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.RPRSNTV_ID
			, 'U'
		);
	ELSIF DELETING THEN
		INSERT INTO PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL (
			  IF_SEQ
            , USER_ID
            , BPLC_ID
            , APPLC_BEGIN_DE
            , APPLC_END_DE
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , RPRSNTV_ID
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_SPLDMD_REPORTR_BPLC_REL_SEQ.NEXTVAL
            , :OLD.USER_ID
            , :OLD.BPLC_ID
            , :OLD.APPLC_BEGIN_DE
            , :OLD.APPLC_END_DE
            , :OLD.REGISTER_ID
            , :OLD.REGIST_DT
            , :OLD.REGIST_IP
            , :OLD.UPDUSR_ID
            , :OLD.UPDT_DT
            , :OLD.UPDT_IP
            , :OLD.RPRSNTV_ID
			, 'D'
		);
	END IF;

EXCEPTION
	WHEN OTHERS THEN
		RAISE_APPLICATION_ERROR(-20005, SQLERRM);
END;