;;; learn_check.l — 0422e C3: 학습 점수기의 네이티브(Maru) 패리티.
;;;
;;; C 가 방출한 (lp-w 가중치 10, lp-rows 특징 행렬, lp-expect 기대 인덱스) 만 읽어서
;;; score = Σ w_i·f_i 를 **정수 산술로 다시 계산**하고 argmax 를 고른다.
;;; 부동소수 없음. Maru 함정(정수 0 은 truthy)을 피해 비교는 =, > 만 쓴다.

(define-function lp-nth (xs i) (if (= i 0) (car xs) (lp-nth (cdr xs) (- i 1))))

(define-function lp-dot (w f acc)
  (if (not (pair? w)) acc
      (lp-dot (cdr w) (cdr f) (+ acc (* (car w) (car f))))))

(define-function lp-argmax (rows w best bi i)
  (if (not (pair? rows)) (list best bi)
      (let ((s (lp-dot w (car rows) 0)))
        (if (> s best)
            (lp-argmax (cdr rows) w s i (+ i 1))
            (lp-argmax (cdr rows) w best bi (+ i 1))))))

(define-function lp-check (r)
  (let ((best (car r)) (bi (car (cdr r))))
    (print "LP-MARU pick=" bi " score=" best "\n")
    (if (= bi lp-expect) (print "LP-PARITY-PASS\n") (print "LP-PARITY-FAIL\n"))))

(lp-check (lp-argmax lp-rows lp-w -1000000000 -1 0))