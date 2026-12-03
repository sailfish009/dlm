;;; native_a1/learn.l — Maru-native rule learner / active revision.
;;; 규칙 = (label ((idx value) ...)), label ∈ {"allow","deny"}.
;;; 요청 = (id role resource action mfa time), idx 1..5.
(define-function n-nth (xs n) (if (= n 0) (car xs) (n-nth (cdr xs) (- n 1))))
(define-function n-len (xs) (if xs (+ 1 (n-len (cdr xs))) 0))
(define-function n-mod (a b) (if (< a b) a (n-mod (- a b) b)))
(define-function n-take (xs n) (if (or (= n 0) (not xs)) () (cons (car xs) (n-take (cdr xs) (- n 1)))))
(define-function n-dropn (xs n) (if (or (= n 0) (not xs)) xs (n-dropn (cdr xs) (- n 1))))
(define-function n-match (attrs req)
  (if attrs
      (if (equal (l-nth req (l-nth (car attrs) 0)) (l-nth (car attrs) 1))
          (n-match (cdr attrs) req) false)
      true))

(define-function n-last (xs) (if (cdr xs) (n-last (cdr xs)) (car xs)))

(define-function n-msupport (rules req)
  (if rules
      (if (n-match (l-nth (car rules) 1) req)
          (+ 1 (n-msupport (cdr rules) req))
          (n-msupport (cdr rules) req))
      0))

(define-function n-match2 (attrs req)
  (if attrs
      (if (equal (l-nth req (l-nth (car attrs) 0)) (l-nth (car attrs) 1))
          (+ 1 (n-match2 (cdr attrs) req)) 0)
      0))

(define-function n-has-idx (attrs i)
  (if attrs (if (equal (l-nth (car attrs) 0) i) true (n-has-idx (cdr attrs) i)) false))


(define-function n-hit (lab rules req)
  (if rules
      (if (and (equal (car (car rules)) lab) (n-match (l-nth (car rules) 1) req)) true
          (n-hit lab (cdr rules) req))
      false))

(define-function n-predict (rules req)
  (if (n-hit NBAD rules req) NBAD (if (n-hit NGOOD rules req) NGOOD NDEFAULT)))

(define-function n-err (rules ex)
  (if ex
      (if (equal (n-predict rules (car (car ex))) (l-nth (car ex) 1))
          (n-err rules (cdr ex)) (+ 1 (n-err rules (cdr ex))))
      0))

(define-function n-size (rules)
  (if rules (+ 1 (n-len (l-nth (car rules) 1)) (n-size (cdr rules))) 0))

(define-function n-cost (rules ex) (+ (* 100 (n-err rules ex)) (* 5 (n-size rules))))

(define-function n-ok (lab attrs ex)
  (if ex
      (if (and (n-match attrs (car (car ex))) (not (equal (l-nth (car ex) 1) lab)))
          false (n-ok lab attrs (cdr ex)))
      true))

(define-function n-drop (lab attrs ex)
  (if attrs
      (let ((rest (n-drop lab (cdr attrs) ex)))
        (if (and (n-ok lab rest ex) (> (n-len rest) 1)) rest (cons (car attrs) rest)))
      ()))

(define-function n-attrs (req i)
  (if (> i NARITY) () (cons (list i (l-nth req i)) (n-attrs req (+ i 1)))))

(define-function n-rule-from (ex exs)
  (let* ((req (car ex)) (lab (l-nth ex 1))
         (attrs (n-attrs req 1)))
    (list lab (n-drop lab attrs exs))))

(define-function n-spec-vals (rule bad i vals)
  (if vals
      (if (equal (car vals) (l-nth (car bad) i))
          (n-spec-vals rule bad i (cdr vals))
          (cons (list (car rule)
                      (l-append (l-nth rule 1) (list (list i (car vals)))))
                (n-spec-vals rule bad i (cdr vals))))
      ()))

(define-function n-spec (rule bad i)
  (if (> i NARITY) ()
      (if (n-has-idx (l-nth rule 1) i)
          (n-spec rule bad (+ i 1))
          (l-append (n-spec-vals rule bad i (n-nth NDOM i))
                    (n-spec rule bad (+ i 1))))))

(define-function n-subst (rules old new)
  (if rules (cons (if (equal (car rules) old) new (car rules))
                  (n-subst (cdr rules) old new)) ()))

(define-function n-cands (rules bad ex)
  (let ((out (list (cons (n-rule-from bad ex) rules))))
    (list-do r rules
      (if (and (not (equal (car r) (l-nth bad 1)))
               (n-match (l-nth r 1) (car bad)))
          (list-do nr (n-spec r bad 1)
            (set out (cons (n-subst rules r nr) out)))
          ()))
    out))

(define-function n-cert (rules cert)
  (if cert
      (if (equal (n-predict rules (car (car cert))) (l-nth (car cert) 1))
          (n-cert rules (cdr cert)) false)
      true))

(define-function n-best (cands base ex cert best bestc)
  (if cands
      (let ((c (n-cost (car cands) ex)))
        (if (and (n-cert (car cands) cert) (< c bestc))
            (n-best (cdr cands) base ex cert (car cands) c)
            (n-best (cdr cands) base ex cert best bestc)))
      (if (< bestc (n-cost base ex)) best base)))

(define-function n-revise (rules exs)
  (let* ((bad (n-last exs)) (base (n-cost rules exs))
         (cert (n-take exs 20))
         (cands (n-cands rules bad exs)))
    (n-best cands rules exs cert rules base)))


(define-function n-acc-ex (rules ex)
  (if ex
      (if (equal (n-predict rules (car (car ex))) (l-nth (car ex) 1))
          (+ 1 (n-acc-ex rules (cdr ex))) (n-acc-ex rules (cdr ex)))
      0))

(define-function n-labeled? (req lab)
  (if lab (if (equal (car (car lab)) req) true (n-labeled? req (cdr lab))) false))

(define-function n-support (rules req lab)
  (if rules
      (if (and (equal (car (car rules)) (n-predict rules req))
               (n-match (l-nth (car rules) 1) req))
          (+ 1 (n-support (cdr rules) req lab))
          (n-support (cdr rules) req lab))
      0))

(define-function n-near (rules req)
  (if rules
      (if (and (equal (car (car rules)) "allow")
               (>= (n-match2 (l-nth (car rules) 1) req) 2))
          true (n-near (cdr rules) req))
      false))

