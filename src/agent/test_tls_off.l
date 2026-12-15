;;; 대조군: 신뢰 앵커 없음 -> 같은 서버·같은 인증서인데 검증이 실패해야 한다.
(define tseed (memory-block 64))
(define ur (file-open "/dev/urandom" "r"))
(define-function tfill (i) (if (< i 32) (begin (set-memory-block/at tseed i (file-read-byte ur)) (tfill (+ i 1))) 0))
(tfill 0)
(emit "TLS-SEED" (mb-tls-seed tseed 32))
(emit "TLS-TIME" (mb-tls-time (mb-epoch 0 0) 0))
(emit "TLS-OFF-RET" (mb-tls-fetch 2130706433 16781659))
(emit "TLS-OFF-ERR" (mb-tls-error 0 0))
