(define arm-worlds (list (list (list 0 1 0 0 0 1 1 0 0 0 0 1 0 0 0 1 0 0 0 0 0 0 0 1 0 1 0 0 0 1 1 0 0 0 0 0 0 1 0 0 1 0 1 1 0 0 0 1 1 1 0 0 1 1 0 0 1 1 0 0 1 0 1 0) (list 0 0 0) (list 3 3 3 4 5) (list 1 1 1 0 0 0 0 0) (list 1 1 1 0 0 0 0 0) (list 1 1 1 0 0 0 0 0) 0 0) (list (list 0 1 1 1 1 1 1 1 0 0 0 0 1 0 0 1 1 0 0 1 1 0 0 1 0 0 0 0 1 0 0 0 0 1 0 1 0 0 0 1 0 0 0 0 1 0 1 1 0 1 0 0 1 1 0 1 1 0 0 1 1 0 0 0) (list 0 0 0) (list 4 4 4 5 5) (list 1 1 1 1 0 0 0 0) (list 1 1 1 1 0 0 0 0) (list 1 1 1 1 0 0 0 0) 0 0) (list (list 0 1 1 1 0 0 0 1 0 0 0 0 0 0 0 1 0 1 0 1 0 1 1 0 0 0 0 0 0 0 1 0 0 0 0 0 0 1 0 0 0 1 0 1 0 0 0 1 1 1 0 1 1 0 0 1 1 0 1 1 0 0 0 0) (list 0 0 0) (list 3 4 5 5 5) (list 1 0 1 0 0 0 1 1) (list 1 0 1 0 0 0 1 1) (list 1 1 1 0 0 0 0 0) 9 9) (list (list 0 1 1 0 0 1 1 1 0 0 1 0 1 0 1 1 1 1 0 0 0 0 1 1 0 0 1 0 0 0 1 1 0 1 0 0 0 1 0 0 1 1 1 1 1 0 0 0 0 0 0 0 1 1 0 1 1 1 0 0 0 1 1 0) (list 0 0 0) (list 4 4 5 5 5) (list 1 1 1 1 0 0 0 0) (list 1 0 1 1 0 0 1 1) (list 1 1 1 1 0 0 0 0) 0 11) (list (list 0 0 1 0 0 1 0 1 1 0 1 1 1 1 0 0 1 0 0 0 0 1 1 0 0 1 1 0 0 0 1 1 1 0 0 1 0 0 0 0 1 1 1 0 1 0 1 0 0 1 0 0 1 0 0 0 0 1 1 0 1 1 1 0) (list 0 0 0) (list 3 3 3 3 4) (list 1 1 1 0 0 1 0 0) (list 1 1 1 0 0 1 0 0) (list 1 1 1 0 0 0 0 0) 5 5) (list (list 0 0 0 1 1 0 0 1 1 0 1 0 0 0 1 0 0 0 0 0 1 1 0 0 0 1 1 0 0 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1 1 0 1 1 1 0 0 0 0 0 0 0 0 1 0 0 0 1 0 0) (list 0 0 0) (list 4 4 4 4 4) (list 1 1 1 0 0 1 1 0) (list 1 1 1 0 0 1 1 0) (list 1 1 1 1 0 0 0 0) 13 13)))
(define arm-expect (list 27 38))
;;; arm_check.l — 0426: A4 팔 합계(combined 18 vs pair_only 38)의 Maru 독립 재계산.
;;; 팔별 선택 마스크만 받아 E·truth 로 pe 를 다시 계산하고 합을 비교한다(가중치·적합은 재현 대상 아님).

(define-function ac-nth (xs i) (if (= i 0) (car xs) (ac-nth (cdr xs) (- i 1))))
(define-function ac-bit (row i) (if (= i 0) (car row) (ac-bit (cdr row) (- i 1))))

;; 한 세계의 pe (mask 로 예측, tru 로 채점)
(define-function ac-pe (E m tru x y n)
  (if (= x 8) n
      (let* ((i (+ (* x 8) y))
             (e (ac-bit E i))
             (mb (ac-bit m x))
             (tb (ac-bit tru x))
             (pred (if (= e 1) (if (= mb 1) 0 1) 0))
             (tr   (if (= e 1) (if (= tb 1) 0 1) 0)))
        (ac-pe E m tru (if (= y 7) (+ x 1) x) (if (= y 7) 0 (+ y 1))
               (if (= pred tr) n (+ n 1))))))

(define-function ac-run (ws sc sp)
  (if (not (pair? ws))
      (begin
        (print "ARM-MARU sum_combined=" sc " sum_pair=" sp "\n")
        (if (and (= sc (ac-nth arm-expect 0)) (= sp (ac-nth arm-expect 1)))
            (print "ARM-PARITY-PASS\n")
            (print "ARM-PARITY-FAIL\n")))
      (let* ((w (car ws))
             (E (ac-nth w 0)) (mc (ac-nth w 3)) (mp (ac-nth w 4)) (tru (ac-nth w 5)))
        (ac-run (cdr ws)
                (+ sc (ac-pe E mc tru 0 0 0))
                (+ sp (ac-pe E mp tru 0 0 0))))))

(ac-run arm-worlds 0 0)
