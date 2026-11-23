-- [IF/연계 변경관리메타] 트리거 생성
CREATE OR REPLACE TRIGGER PETTXN.TRG_IF_MAS_CHMNGMT_META
AFTER INSERT OR UPDATE OR DELETE
ON PETTXN.TB_MAS_CHMNGMT_META
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		INSERT INTO PETTXN.IF_MAS_CHMNGMT_META (
			  IF_SEQ
            , SPNSHT_ID
            , TABLE_ID
            , COLUMN_ID
            , BEFORE_VALUE
            , AFTER_VALUE
            , OUTPT_AT
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , OFF_REGIST_DT
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CHMNGMT_META_SEQ.NEXTVAL
            , :NEW.SPNSHT_ID
            , :NEW.TABLE_ID
            , :NEW.COLUMN_ID
            , :NEW.BEFORE_VALUE
            , :NEW.AFTER_VALUE
            , :NEW.OUTPT_AT
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.OFF_REGIST_DT
			, 'I'
		);
	ELSIF UPDATING THEN
		INSERT INTO PETTXN.IF_MAS_CHMNGMT_META (
			  IF_SEQ
            , SPNSHT_ID
            , TABLE_ID
            , COLUMN_ID
            , BEFORE_VALUE
            , AFTER_VALUE
            , OUTPT_AT
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , OFF_REGIST_DT
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CHMNGMT_META_SEQ.NEXTVAL
            , :NEW.SPNSHT_ID
            , :NEW.TABLE_ID
            , :NEW.COLUMN_ID
            , :NEW.BEFORE_VALUE
            , :NEW.AFTER_VALUE
            , :NEW.OUTPT_AT
            , :NEW.REGISTER_ID
            , :NEW.REGIST_DT
            , :NEW.REGIST_IP
            , :NEW.OFF_REGIST_DT
			, 'U'
		);
	ELSIF DELETING THEN
		INSERT INTO PETTXN.IF_MAS_CHMNGMT_META (
			  IF_SEQ
            , SPNSHT_ID
            , TABLE_ID
            , COLUMN_ID
            , BEFORE_VALUE
            , AFTER_VALUE
            , OUTPT_AT
            , REGISTER_ID
            , REGIST_DT
            , REGIST_IP
            , OFF_REGIST_DT
			, FLAG
		) VALUES (
			  PETTXN.IF_MAS_CHMNGMT_META_SEQ.NEXTVAL
            , :OLD.SPNSHT_ID
            , :OLD.TABLE_ID
            , :OLD.COLUMN_ID
            , :OLD.BEFORE_VALUE
            , :OLD.AFTER_VALUE
            , :OLD.OUTPT_AT
            , :OLD.REGISTER_ID
            , :OLD.REGIST_DT
            , :OLD.REGIST_IP
            , :OLD.OFF_REGIST_DT
			, 'D'
		);
	END IF;

EXCEPTION
	WHEN OTHERS THEN
		RAISE_APPLICATION_ERROR(-20005, SQLERRM);
END;