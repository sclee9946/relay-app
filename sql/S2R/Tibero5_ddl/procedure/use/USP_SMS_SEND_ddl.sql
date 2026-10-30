CREATE OR REPLACE PROCEDURE PETTXN.USP_SMS_SEND(V_PROCEDURE_NM  IN  VARCHAR)
IS
/*-----------------------------------------------------------------------------
제  목 : SMS 문자 발송
내  용 : SMS 문자 발송
사용법 : EXEC PETTXN.USP_SMS_SEND(:V_PROCEDURE_NM)
------------------------------------------------------------------------------*/

MSG_ID VARCHAR2(20);

BEGIN
	-- 시퀀스 생성
	SELECT SDK_SMS_SEQ.NEXTVAL@DL_HOME INTO MSG_ID
	FROM DUAL;

	INSERT INTO SDK_SMS_SEND@DL_HOME (
		  MSG_ID            /* 1.고유 메시지 구분값(자동증가 key) */
		, USER_ID           /* 2.회원ID (KT에서 지정받은값사용 kpetro7) */
		, SCHEDULE_TYPE		/* 3.발송시점 구분(즉시전송 : 0, 예약전송 : 1) (Default '0') */
		, SUBJECT           /* 4.제목 */
		, SMS_MSG           /* 5.발송 SMS 메시지(80byte) */
		, NOW_DATE          /* 6.DB 입력 시간:YYYYMMDDHHMMSS */
		, SEND_DATE         /* 7.발송 희망 시간: YYYYMMDDHHMMSS */
		, CALLBACK          /* 8.콜백번호(회신번호) 보내는 사람 휴대폰 번호 */
		, DEST_COUNT        /* 9.수신자 목록 개수(Max:100) */
		, DEST_INFO         /* 10.받는 사람 이름과 휴대폰 번호 */
		, RESERVED1         /* 11.여분필드1(문자구분코드) */
	) VALUES (
		  MSG_ID            /* 시퀀스 */
		, 'kpetro7'
		, 0
		, ''
		, V_PROCEDURE_NM || ' ERROR'
		, TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS')
		, TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS')
		, '15777055'
		, 1
		, '^01096180915'
		, 'RELAY_' || LPAD(MSG_ID, 14, '0')
	);

	COMMIT;
END;
