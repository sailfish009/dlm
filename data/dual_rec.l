(define-function dual-fact (n) (if (= n 0) 1 (* n (dual-fact (- n 1)))))
