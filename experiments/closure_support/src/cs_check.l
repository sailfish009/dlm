;;; cs_check.l — 0424: closure 지지 검사의 Maru 독립 재계산.
;;;
;;; C 가 방출한 (cs-atoms closure, cs-supports 문장별 토큰, cs-sham 토큰, cs-expect (real_missing sham_missing))
;;; 만 읽어 리스트 membership 으로 다시 센다. 문자열 비교만 사용, 부동소수 없음.

(define-function cs-nth (xs i) (if (= i 0) (car xs) (cs-nth (cdr xs) (- i 1))))

(define-function cs-member (k xs)
  (if (not (pair? xs)) 0 (if (equal k (car xs)) 1 (cs-member k (cdr xs)))))

(define-function cs-miss-tok (toks atoms n)
  (if (not (pair? toks)) n
      (cs-miss-tok (cdr toks) atoms (if (= 1 (cs-member (car toks) atoms)) n (+ n 1)))))

(define-function cs-miss-rows (rows atoms n)
  (if (not (pair? rows)) n
      (cs-miss-rows (cdr rows) atoms (+ n (cs-miss-tok (car rows) atoms 0)))))

(define-function cs-check (real sham)
  (print "CS-MARU real_missing=" real " sham_missing=" sham "\n")
  (if (and (= real (cs-nth cs-expect 0)) (= sham (cs-nth cs-expect 1)))
      (print "CS-PARITY-PASS\n")
      (print "CS-PARITY-FAIL\n")))

(cs-check (cs-miss-rows cs-supports cs-atoms 0) (cs-miss-tok cs-sham cs-atoms 0))