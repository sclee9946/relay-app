-- [IF/연계 사업장수동변경이력정보] 트리거 생성
CREATE OR REPLACE TRIGGER PETTXN.TRG_IF_MAS_BPLC_CHGHST_MT
AFTER INSERT OR UPDATE OR DELETE
ON PETTXN.TB_MAS_BPLC_CHGHST_MT
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		INSERT INTO PETTXN.IF_MAS_BPLC_CHGHST_MT (
			  IF_SEQ
            , BPLC_ID
            , OFF_REGIST_DT
            , CHCCTT
            , REASON
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , SEQ
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_BPLC_CHGHST_MT_SEQ.NEXTVAL
            , :NEW.BPLC_ID
            , :NEW.OFF_REGIST_DT
            , :NEW.CHCCTT
            , :NEW.REASON
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.SEQ
			, 'I'
		);
	ELSIF UPDATING THEN
		INSERT INTO PETTXN.IF_MAS_BPLC_CHGHST_MT (
			  IF_SEQ
            , BPLC_ID
            , OFF_REGIST_DT
            , CHCCTT
            , REASON
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , SEQ
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_BPLC_CHGHST_MT_SEQ.NEXTVAL
            , :NEW.BPLC_ID
            , :NEW.OFF_REGIST_DT
            , :NEW.CHCCTT
            , :NEW.REASON
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.UPDUSR_ID
            , :NEW.UPDT_DT
            , :NEW.UPDT_IP
            , :NEW.SEQ
			, 'U'
		);
	ELSIF DELETING THEN
		INSERT INTO PETTXN.IF_MAS_BPLC_CHGHST_MT (
			  IF_SEQ
            , BPLC_ID
            , OFF_REGIST_DT
            , CHCCTT
            , REASON
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , UPDUSR_ID
            , UPDT_DT
            , UPDT_IP
            , SEQ
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_BPLC_CHGHST_MT_SEQ.NEXTVAL
            , :OLD.BPLC_ID
            , :OLD.OFF_REGIST_DT
            , :OLD.CHCCTT
            , :OLD.REASON
            , :OLD.REGISTER_ID
            , :OLD.REGIST_DT
            , :OLD.REGIST_IP
            , :OLD.UPDUSR_ID
            , :OLD.UPDT_DT
            , :OLD.UPDT_IP
            , :OLD.SEQ
			, 'D'
		);
	END IF;

EXCEPTION
	WHEN OTHERS THEN
		RAISE_APPLICATION_ERROR(-20005, SQLERRM);
END;