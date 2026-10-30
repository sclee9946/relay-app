package com.relay.service;

import com.relay.domain.ErrorHist;
import com.relay.repository.source.ErrorHistRepository;
import com.relay.repository.source.SmsNotifyRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * 테이블 처리 실패 시: 실패 로그 저장 + KT 문자 알림 발송을 함께 수행한다. (요구사항 21, 22, 23)
 * REQUIRES_NEW 로 별도 트랜잭션에서 커밋하여, 실패한 업무 테이블의 롤백과 무관하게 실패 로그/알림은 반드시 남도록 한다.
 */
@Service
public class NotificationService {

    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);

    private final ErrorHistRepository errorHistRepository;
    private final SmsNotifyRepository smsNotifyRepository;

    public NotificationService(ErrorHistRepository errorHistRepository, SmsNotifyRepository smsNotifyRepository) {
        this.errorHistRepository = errorHistRepository;
        this.smsNotifyRepository = smsNotifyRepository;
    }

    @Transactional(transactionManager = "sourceTransactionManager", propagation = Propagation.REQUIRES_NEW)
    public void notifyFailure(String batchId, String tableNm, String errorCd, String errorMsg) {
        try {
            errorHistRepository.insert(new ErrorHist(batchId, tableNm, errorCd, errorMsg, LocalDateTime.now()));
            smsNotifyRepository.sendFailureAlert(batchId, tableNm);
        } catch (Exception e) {
            // 알림/로그 저장 자체가 실패하더라도 배치 전체 흐름에는 영향을 주지 않는다. 표준 로그로만 남긴다.
            log.error("실패 알림 처리 중 오류 발생. batchId={}, table={}", batchId, tableNm, e);
        }
    }
}
