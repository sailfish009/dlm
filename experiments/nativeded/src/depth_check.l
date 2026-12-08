;;; 깊이 대비 라이브러리 크기·작업비 독립 검증(Maru).
(define-function dp-nth (l k) (while (> k 0) (set l (cdr l)) (set k (- k 1))) (car l))
(define dp-ok 0) (define dp-bad 0) (define dp-lin 1)
(define rs dp-rows)
(while (pair? rs)
  (let ((r (car rs)))
    (let ((d (dp-nth r 0)) (lib (dp-nth r 1)) (wf (dp-nth r 2)) (wl (dp-nth r 3)))
      ;; (1) 라이브러리 크기 == 깊이
      (if (= lib d) (set dp-ok (+ dp-ok 1)) (set dp-bad (+ dp-bad 1)))
      ;; (2) work_flat = 200*(d-1), work_lib = (d-1) + 200
      (if (= wf (* 200 (if (> d 1) (- d 1) 1))) 0 (set dp-bad (+ dp-bad 1)))
      (if (= wl (+ (if (> d 1) (- d 1) 1) 200)) 0 (set dp-bad (+ dp-bad 1)))))
  (set rs (cdr rs)))
(print "DEPTH-MARU ok=" dp-ok " bad=" dp-bad "\n")
(if (and (= dp-bad 0) (= dp-ok 6)) (print "DEPTH-PARITY-PASS\n") (print "DEPTH-PARITY-FAIL\n"))
