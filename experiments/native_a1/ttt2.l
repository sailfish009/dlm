;;; native_a1/ttt2.l — Tic-Tac-Toe native covering (precision/support 게이트).
(load "active_policy_v0.0001/state/ttt-native.l")
(load "dlm_v0.0286/experiments/native_a1/learn.l")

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

(define-function n-cover (exs rules)
  (if exs
      (let ((e (car exs)))
        (if (or (not (n-pos? e)) (n-hit NGOOD rules (car e)))
            (n-cover (cdr exs) rules)
            (let* ((r (n-rule-from e TTT-TRAIN))
                   (c (n-cov TTT-TRAIN r)))
              (if (and (>= (car c) 3) (= (l-nth c 1) 0))
                  (n-cover (cdr exs) (cons r rules))
                  (n-cover (cdr exs) rules)))))
      rules))

(define R (n-cover TTT-TRAIN ()))
(print "COVER2 rules=" (n-len R) " train=" (n-acc-ex R TTT-TRAIN)
       "/" (n-len TTT-TRAIN) " test=" (n-acc-ex R TTT-TEST)
       "/" (n-len TTT-TEST) "\n")
