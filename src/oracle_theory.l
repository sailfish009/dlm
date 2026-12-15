;; oracle_theory.l — 독립 기호 커널: 명제 이론 평가 + 오류 재계산 (C와 독립 구현).
;; 구조 고정: u0=AND(0,1,2) u1=OR(3,4) u2=2of3(5,6,7) u3=AND(8,9) goal=2of4(10,11,12,13).
(define-function th-lv (pol a vals) (let ((v (l-nth vals a))) (if (= (l-nth pol a) 1) v (if (= v 0) 1 0))))
(define-function th-all (xs) (if (not (pair? xs)) 1 (if (= (car xs) 0) 0 (th-all (cdr xs)))))
(define-function th-any (xs) (if (not (pair? xs)) 0 (if (= (car xs) 1) 1 (th-any (cdr xs)))))
(define-function th-cnt (xs acc) (if (not (pair? xs)) acc (th-cnt (cdr xs) (+ acc (car xs)))))
(define-function th-ge (xs m) (if (>= (th-cnt xs 0) m) 1 0))
(define-function th-eval (pol x)
  (let ((v0 (th-all (list (th-lv pol 0 x) (th-lv pol 1 x) (th-lv pol 2 x)))))
    (let ((v1 (th-any (list (th-lv pol 3 x) (th-lv pol 4 x)))))
      (let ((v2 (th-ge (list (th-lv pol 5 x) (th-lv pol 6 x) (th-lv pol 7 x)) 2)))
        (let ((v3 (th-all (list (th-lv pol 8 x) (th-lv pol 9 x)))))
          (let ((vals (l-append x (list v0 v1 v2 v3))))
            (th-ge (list (th-lv pol 10 vals) (th-lv pol 11 vals) (th-lv pol 12 vals) (th-lv pol 13 vals)) 2)))))))
(define-function th-err (pol data acc)
  (if (not (pair? data)) acc
    (th-err pol (cdr data) (+ acc (if (= (th-eval pol (car (car data))) (car (cdr (car data)))) 0 1)))))