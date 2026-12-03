;;; native_a1/ttt.l — Tic-Tac-Toe를 Maru에서 배치 학습(positive DNF + MDL).
(load "active_policy_v0.0001/state/ttt-native.l")
(load "dlm_v0.0286/experiments/native_a1/learn.l")

(define-function n-pos? (e) (equal (l-nth e 1) NGOOD))
(define-function n-filter (ex keep)
  (if ex (if (keep (car ex)) (cons (car ex) (n-filter (cdr ex) keep))
             (n-filter (cdr ex) keep)) ()))

(define-function n-cover (exs rules)
  (if exs
      (let* ((e (car exs)))
        (if (or (not (n-pos? e)) (n-hit NGOOD rules (car e)))
            (n-cover (cdr exs) rules)
            (let* ((r (n-rule-from e TTT-TRAIN))
                   (rules2 (cons r rules)))
              (if (< (n-cost rules2 TTT-TRAIN) (n-cost rules TTT-TRAIN))
                  (n-cover (cdr exs) rules2)
                  (n-cover (cdr exs) rules)))))
      rules))

(define R1 (n-cover TTT-TRAIN ()))
(print "COVER rules=" (n-len R1) " train=" (n-acc-ex R1 TTT-TRAIN)
       "/" (n-len TTT-TRAIN) " test=" (n-acc-ex R1 TTT-TEST)
       "/" (n-len TTT-TEST) "\n")

;;; false positive에 대한 negative exception
(define-function n-fps (ex rules acc)
  (if ex
      (if (and (n-pos? (car ex)) (equal (n-predict rules (car (car ex))) NBAD))
          (n-fps (cdr ex) rules acc)
          (if (and (not (n-pos? (car ex))) (equal (n-predict rules (car (car ex))) NGOOD))
              (n-fps (cdr ex) rules (cons (car ex) acc))
              (n-fps (cdr ex) rules acc)))
      acc))
(define FPS (n-fps TTT-TRAIN R1 ()))
(print "FPS " (n-len FPS) "\n")

(define-function n-except (exs rules)
  (if exs
      (let* ((e (car exs)) (r (n-rule-from e TTT-TRAIN))
             (rules2 (cons r rules)))
        (if (< (n-cost rules2 TTT-TRAIN) (n-cost rules TTT-TRAIN))
            (n-except (cdr exs) rules2) (n-except (cdr exs) rules)))
      rules))
(define R2 (n-except FPS R1))
(print "EXCEPT rules=" (n-len R2) " train=" (n-acc-ex R2 TTT-TRAIN)
       "/" (n-len TTT-TRAIN) " test=" (n-acc-ex R2 TTT-TEST)
       "/" (n-len TTT-TEST) "\n")
