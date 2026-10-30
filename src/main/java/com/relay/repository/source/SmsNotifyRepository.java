package com.relay.repository.source;

import com.relay.config.RelayAppProperties;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.nio.charset.StandardCharsets;

/**
 * 실패 알림용 KT 문자 발송 리포지토리.
 *
 * 아래 두 SQL 을 그대로 사용한다 (사용자 제공 규격).
 *
 *   1) 메시지 ID 채번:
 *      SELECT {sequenceName}@{dbLink} MSG_ID FROM DUAL
 *
 *   2) 발송 요청 INSERT:
 *      INSERT INTO {tableName}@{dbLink} (
 *          MSG_ID, USER_ID, SCHEDULE_TYPE, SUBJECT, SMS_MSG,
 *          NOW_DATE, SEND_DATE, CALLBACK, DEST_COUNT, DEST_INFO, RESERVED1
 *      ) VALUES (
 *          ?, {userId}, 0, '', ?,
 *          TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS'), TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS'), {callbackNo}, 1, {receiverNo}, 'RELAY_'||LPAD(?,14,'0')
 *      )
 *
 * dbLink / sequenceName / tableName / userId / callbackNo / receiverNo 는 application.yml 의
 * relay-app.sms.* 값을 사용하여 하드코딩을 피한다.
 */
@Repository
public class SmsNotifyRepository {

    /** SMS_MSG 컬럼은 80byte 제한이나, 여유를 두어 최대 120byte 까지만 허용한다. */
    private static final int MAX_MSG_BYTES = 120;

    private final JdbcTemplate sourceJdbcTemplate;
    private final RelayAppProperties props;

    public SmsNotifyRepository(@Qualifier("sourceJdbcTemplate") JdbcTemplate sourceJdbcTemplate,
                                RelayAppProperties props) {
        this.sourceJdbcTemplate = sourceJdbcTemplate;
        this.props = props;
    }

    public void sendFailureAlert(String batchId, String tableNm) {
        if (!props.getSms().isEnabled()) {
            return;
        }

        RelayAppProperties.Sms sms = props.getSms();
        String linkSuffix = "@" + sms.getDbLink();

        // 1) 메시지 ID 채번
        String seqSql = "SELECT " + sms.getSequenceName() + linkSuffix + " MSG_ID FROM DUAL";
        Number msgIdNum = sourceJdbcTemplate.queryForObject(seqSql, Number.class);
        long msgId = msgIdNum.longValue();

        // 2) 발송 요청 INSERT
        String content = String.format("[배치 실패] batchId=%s, table=%s", batchId, tableNm);
        String sndMsg = truncateToBytes(content, MAX_MSG_BYTES);

        String insertSql = "INSERT INTO " + sms.getTableName() + linkSuffix + " ("
                + "MSG_ID, USER_ID, SCHEDULE_TYPE, SUBJECT, SMS_MSG, "
                + "NOW_DATE, SEND_DATE, CALLBACK, DEST_COUNT, DEST_INFO, RESERVED1"
                + ") VALUES ("
                + "?, ?, 0, '', ?, "
                + "TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS'), TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS'), ?, 1, ?, "
                + "'RELAY_'||LPAD(?, 14, '0')"
                + ")";

        sourceJdbcTemplate.update(insertSql,
                msgId,                              // MSG_ID
                sms.getUserId(),                     // USER_ID
                sndMsg,                              // SMS_MSG
                sms.getCallbackNo(),                  // CALLBACK
                "^" + sms.getReceiverNo(),            // DEST_INFO
                msgId                                // RESERVED1 의 LPAD 대상
        );
    }

    /**
     * UTF-8 바이트 기준으로 maxBytes 를 넘지 않도록 자르되, 멀티바이트 문자가 잘리지 않도록 한다.
     */
    private String truncateToBytes(String text, int maxBytes) {
        if (text == null) {
            return "";
        }
        byte[] bytes = text.getBytes(StandardCharsets.UTF_8);
        if (bytes.length <= maxBytes) {
            return text;
        }
        int end = maxBytes;
        // UTF-8 연속 바이트(0b10xxxxxx) 중간에서 잘리지 않도록 경계 보정
        while (end > 0 && (bytes[end] & 0xC0) == 0x80) {
            end--;
        }
        return new String(bytes, 0, end, StandardCharsets.UTF_8);
    }
}
