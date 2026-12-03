;;; native_a1 — Maru-native active policy loop (no Python learning).
(load "experiments/native_a1/world.l")
(load "src/dlm/active.l")

(define-function n-acc (rules reqs)
  (if reqs
      (if (equal (n-predict rules (car reqs)) (n-truth (car reqs)))
          (+ 1 (n-acc rules (cdr reqs))) (n-acc rules (cdr reqs)))
      0))

(define SEED-RULE (list "allow" (list (list 1 "admin") (list 3 "read"))))
(define-function n-seed-req (reqs)
  (if reqs
      (if (and (equal (l-nth (car reqs) 1) "admin") (equal (l-nth (car reqs) 3) "read"))
          (car reqs) (n-seed-req (cdr reqs)))
      ()))
(define SREQ (n-seed-req REQS))
(define LAB0 (list (list SREQ "allow")))

(define-function n-novel (req lab)
  (if lab
      (if (and (equal (l-nth (car (car lab)) 1) (l-nth req 1))
               (equal (l-nth (car (car lab)) 2) (l-nth req 2))
               (equal (l-nth (car (car lab)) 3) (l-nth req 3)))
          false (n-novel req (cdr lab)))
      true))

(define-function n-rsupport (rule lab)
  (if lab
      (if (n-match (l-nth rule 1) (car (car lab)))
          (+ 1 (n-rsupport rule (cdr lab))) (n-rsupport rule (cdr lab)))
      0))

(define-function n-tent (rules req lab)
  (if rules
      (if (and (n-match (l-nth (car rules) 1) req)
               (< (n-rsupport (car rules) lab) 2))
          true (n-tent (cdr rules) req lab))
      false))

(define-function n-score (req rules lab)
  (let ((a (n-hit "allow" rules req)) (d (n-hit "deny" rules req))
        (bonus (if (n-novel req lab) 150 0)))
    (+ bonus
       (cond ((and a d) 500)
             ((n-tent rules req lab) 400)
             ((not (or a d)) (if (n-near rules req) 300 100))
             (else 0)))))

(define-function n-select (reqs rules lab best bs)
  (if reqs
      (if (n-labeled? (car reqs) lab)
          (n-select (cdr reqs) rules lab best bs)
          (let ((s (n-score (car reqs) rules lab)))
            (if (> s bs) (n-select (cdr reqs) rules lab (car reqs) s)
                (n-select (cdr reqs) rules lab best bs))))
      best))

(define-function n-run (step n lab rules edits l90)
  (if (= step n) (list lab rules edits l90)
      (let* ((q (n-select REQS rules lab () -1))
             (y (n-truth q))
             (lab2 (l-append lab (list (list q y))))
             (pred (n-predict rules q))
             (rules2 (if (equal pred y) rules (n-revise rules lab2)))
             (ed (+ edits (if (equal pred y) 0 1)))
             (ok (n-acc rules2 TEST))
             (l9 (if (and (= l90 -1) (>= (* 10 ok) (* 9 (n-len TEST)))) step l90)))
        (if (equal (n-mod step 10) 0)
            (print "S " step " test=" ok "/" (n-len TEST)
                   " rules=" (n-len rules2) " edits=" ed "\n"))
        (n-run (+ step 1) n lab2 rules2 ed l9))))

(print "TEST n=" (n-len TEST) " POOL n=" (n-len POOL) " seed=" SREQ "\n")
(define R (n-run 0 120 LAB0 (list SEED-RULE) 0 -1))
(define FINAL (l-nth R 1))
(list-do r TEST
  (if (not (equal (n-predict FINAL r) (n-truth r)))
      (print "ERR " r " truth=" (n-truth r) " pred=" (n-predict FINAL r) "\n")))
(print "RULES " (n-len FINAL) " " FINAL "\n")
(print "FINAL test=" (n-acc FINAL TEST) "/" (n-len TEST)
       " pool=" (n-acc FINAL POOL) "/" (n-len POOL)
       " rules=" (n-len FINAL) " edits=" (l-nth R 2) " l90=" (l-nth R 3) "\n")
