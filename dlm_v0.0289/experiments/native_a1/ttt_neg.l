;;; native_a1/ttt3.l — precision-constrained native generalization (TTT).
(load "active_policy_v0.0001/state/ttt-native.l")
(load "dlm_v0.0286/experiments/native_a1/learn.l")
(define NBAD "positive")
(define NGOOD "negative")
(define NDEFAULT "positive")

(define-function n-pos? (e) (equal (l-nth e 1) NGOOD))
(define-function n-cov (ex rule)
  (if ex
      (let ((c (n-cov (cdr ex) rule)))
        (if (n-match (l-nth rule 1) (car (car ex)))
            (if (equal (l-nth (car ex) 1) NGOOD)
                (list (+ 1 (car c)) (l-nth c 1))
                (list (car c) (+ 1 (l-nth c 1))))
            c))
      (list 0 0)))

(define-function n-prec-ok (rule)
  (let ((c (n-cov TTT-TRAIN rule)))
    (and (>= (car c) 5) (>= (* 5 (car c)) (* 9 (+ (car c) (l-nth c 1)))))))

(define-function n-drop-p (lab attrs)
  (if attrs
      (let ((rest (n-drop-p lab (cdr attrs))))
        (if (n-prec-ok (list lab rest)) rest (cons (car attrs) rest)))
      ()))

(define-function n-rule-p (e)
  (list (l-nth e 1) (n-drop-p (l-nth e 1) (n-attrs (car e) 1))))

(define-function n-cover (exs rules)
  (if exs
      (let ((e (car exs)))
        (if (or (not (n-pos? e)) (n-hit NGOOD rules (car e)))
            (n-cover (cdr exs) rules)
            (let* ((r (n-rule-p e)) (c (n-cov TTT-TRAIN r)))
              (if (and (>= (car c) 5) (>= (* 5 (car c)) (* 9 (+ (car c) (l-nth c 1)))))
                  (n-cover (cdr exs) (cons r rules))
                  (n-cover (cdr exs) rules)))))
      rules))

(define R (n-cover TTT-TRAIN ()))
(print "COVER3 rules=" (n-len R) " train=" (n-acc-ex R TTT-TRAIN)
       "/" (n-len TTT-TRAIN) " test=" (n-acc-ex R TTT-TEST)
       "/" (n-len TTT-TEST) "\n")
