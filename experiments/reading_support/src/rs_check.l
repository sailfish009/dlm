;;; rs_check.l — 0423: 최종 문장 support 의 Maru 독립 재계산.
;;;
;;; C 가 방출한 (rs-atoms 원자 문자열, rs-supports 문장별 support 토큰, rs-expect (문장수 원자수 결손))
;;; 만 읽어서 **리스트 membership 만으로** support ⊆ atoms 를 다시 센다.
;;; 결손 수가 C 원장과 다르면 RS-PARITY-FAIL. 부동소수 없음.

(define-function rs-nth (xs i) (if (= i 0) (car xs) (rs-nth (cdr xs) (- i 1))))

(define-function rs-member (k xs)
  (if (not (pair? xs)) 0 (if (equal k (car xs)) 1 (rs-member k (cdr xs)))))

(define-function rs-bad-tok (toks atoms n)
  (if (not (pair? toks)) n
      (rs-bad-tok (cdr toks) atoms
                  (if (= 1 (rs-member (car toks) atoms)) n (+ n 1)))))

(define-function rs-run (rows atoms nbad i)
  (if (not (pair? rows))
      (begin
        (print "RS-MARU sentences=" i " bad=" nbad "\n")
        (if (and (= i (rs-nth rs-expect 0)) (= nbad (rs-nth rs-expect 2)))
            (print "RS-PARITY-PASS\n")
            (print "RS-PARITY-FAIL\n")))
      (rs-run (cdr rows) atoms
              (+ nbad (rs-bad-tok (cdr (car rows)) atoms 0))
              (+ i 1))))

(rs-run rs-supports rs-atoms 0 0)