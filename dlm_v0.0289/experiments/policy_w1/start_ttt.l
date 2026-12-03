;;; W1 규칙을 dlm 0.0285 커널로 실행한다.
(load "active_policy_v0.0001/state/policy_w1b.l")
(define FACTS (p-facts REQS))

(define TBL (car (cdr (l-close FACTS RULES 200000))))

(define-function p-count (truth tbl tp fp fn tn)
  (if truth
      (let* ((row (car truth)) (id (car row)) (lab (l-nth row 1))
             (pred (p-pred-of (quote neg) tbl id)))
        (p-count (cdr truth) tbl
          (if (and (equal pred 0) (equal lab 0)) (+ tp 1) tp)
          (if (and (equal pred 0) (equal lab 1)) (+ fp 1) fp)
          (if (and (equal pred 1) (equal lab 0)) (+ fn 1) fn)
          (if (and (equal pred 1) (equal lab 1)) (+ tn 1) tn)))
      (list tp fp fn tn)))

(define C (p-count TRUTH TBL 0 0 0 0))
(print "W1 n=" (p-len TRUTH) " tp=" (l-nth C 0) " fp=" (l-nth C 1)
       " fn=" (l-nth C 2) " tn=" (l-nth C 3) "\n")
(list-do row TRUTH (print "P " (car row) " " (p-pred-of 'neg TBL (car row)) "\n"))

(define-function p-drop (rules i)
  (if rules (if (equal i 0) (cdr rules)
                (cons (car rules) (p-drop (cdr rules) (- i 1)))) ()))
(define-function p-diff (truth tbl2 n)
  (if truth
      (p-diff (cdr truth) tbl2
        (if (equal (p-pred-of 'neg TBL (car (car truth)))
                   (p-pred-of 'neg tbl2 (car (car truth)))) n (+ n 1)))
      n))
(define-function p-nec (i)
  (if (equal i (p-len RULES)) ()
      (let* ((t2 (car (cdr (l-close FACTS (p-drop RULES i) 200000)))))
        (print "N " i " " (p-diff TRUTH t2 0) "\n")
        (p-nec (+ i 1)))))
(p-nec 0)
