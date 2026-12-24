;;; web_cycle.l — dlm 0.0647: recursive web acquisition -> self-supervised
;;; validation -> shared dual-session history -> persistence.
;;; Uses existing wd-* live/cache fetch + surface-template learning; adds
;;; per-observation self-test question answering and cycle accounting.

(define pv-wc-cycles 0)
(define pv-wc-tests 0)
(define pv-wc-pass 0)
(define pv-wc-last "")
(define pv-wc-saved-cycles 0)
(define pv-wc-saved-tests 0)
(define pv-wc-saved-pass 0)
(define pv-wc-saved-last "")
(define *wc-prev-repl-hook* *extra-repl-hook*)

(define-function wc-topic-of-obs (o)
  (let* ((atom (l-nth o 0))
         (args (l-args atom))
         (cur args) (hit ""))
    (while (and (pair? cur) (= (string-length hit) 0))
      (if (string? (car cur)) (set hit (car cur)) ())
      (set cur (cdr cur)))
    hit))

(define-function wc-selftest-obs (o)
  (let* ((topic (wc-topic-of-obs o)))
    (if (= (string-length topic) 0) false
      (let* ((line (concat-strings "what is " topic))
             (r (wd-ask-core line false 0))
             (facts (l-nth r 6))
             (abst (l-nth r 8))
             (sources (l-nth r 10))
             (answer (l-nth r 12)))
        (and (> facts 0)
             (not (equal abst 'yes))
             (pair? sources)
             (wpm-contains? (wpm-lower answer) (wpm-lower topic)))))))

(define-function wc-cycle (k mode)
  (let* ((before (l-len pv-obs))
         (res (wd-collect k mode))
         (after (l-len pv-obs))
         (i before) (tests 0) (pass 0) (fails ()))
    (while (< i after)
      (let* ((o (l-nth pv-obs i))
             (tp (wc-topic-of-obs o)))
        (if (> (string-length tp) 0)
            (let ()
              (set tests (+ tests 1))
              (if (wc-selftest-obs o)
                  (set pass (+ pass 1))
                (set fails (l-append fails (list tp)))))
          ()))
      (set i (+ i 1)))
    (set pv-wc-cycles (+ pv-wc-cycles 1))
    (set pv-wc-tests (+ pv-wc-tests tests))
    (set pv-wc-pass (+ pv-wc-pass pass))
    (set pv-wc-last "ok")
    (let ((rec (list 'webcycle 'k k
                     'pages (l-len pv-wd-titles)
                     'newobs (- after before)
                     'tests tests 'pass pass
                     'failed (l-len fails) 'failtopics fails
                     'live pv-wd-live-ok 'cache pv-wd-cache-ok)))
      (set pv-dual-history (l-append pv-dual-history (list rec)))
      rec)))

(define-function wc-ask (question)
  (let* ((r (wd-ask-core question false 0))
         (topic (l-nth r 2))
         (facts (l-nth r 6))
         (abst (l-nth r 8))
         (sources (l-nth r 10))
         (answer (l-nth r 12)))
    (list 'webask
      (concat-strings
        (if (string? topic) topic "") "|"
        (number->string facts) "|"
        (if (equal abst 'yes) "yes" "no") "|"
        (wd-join-list sources "," "") "|"
        answer))))

(define-function wc-status ()
  (list 'webstatus
    (concat-strings
      (number->string pv-wc-cycles) "|"
      (number->string pv-wc-tests) "|"
      (number->string pv-wc-pass) "|"
      (number->string (l-len pv-wd-titles)) "|"
      (number->string (l-len pv-obs)) "|"
      (number->string (l-len pv-wd-templates)) "|"
      (number->string pv-wd-live-ok) "|"
      (number->string pv-wd-cache-ok))))

(define-function wc-reset ()
  (wd-reset)
  (set pv-wc-cycles 0)
  (set pv-wc-tests 0)
  (set pv-wc-pass 0)
  (set pv-wc-last "")
  (list 'webreset 'status 'ok))

(define-function wc-write-state (fd)
  (wstr "(set pv-wc-saved-cycles " fd 0) (wstr (number->string pv-wc-cycles) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wc-saved-tests " fd 0) (wstr (number->string pv-wc-tests) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wc-saved-pass " fd 0) (wstr (number->string pv-wc-pass) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wc-saved-last " fd 0) (ax-write-val pv-wc-last fd) (wstr ")\n" fd 0)
  'ok)

(define-function wc-reset-state ()
  (set pv-wc-cycles 0)
  (set pv-wc-tests 0)
  (set pv-wc-pass 0)
  (set pv-wc-last "")
  (set pv-wc-saved-cycles 0)
  (set pv-wc-saved-tests 0)
  (set pv-wc-saved-pass 0)
  (set pv-wc-saved-last "")
  'ok)

(define-function wc-after-load ()
  (set pv-wc-cycles pv-wc-saved-cycles)
  (set pv-wc-tests pv-wc-saved-tests)
  (set pv-wc-pass pv-wc-saved-pass)
  (set pv-wc-last pv-wc-saved-last)
  (wc-status))

(define-function wc-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":webreset") (wc-reset))
      ((equal c ":webcycle")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":webcycle K [MODE]")
           (let* ((ks (car (cdr toks))) (k (ld-parse-nat ks))
                  (ms (if (pair? (cdr (cdr toks))) (car (cdr (cdr toks))) "0"))
                  (mode (if (equal ms "1") 1 0)))
             (wc-cycle (if (< k 1) 4 k) mode))))
      ((equal c ":webask")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":webask QUESTION...")
           (wc-ask (md-join (cdr toks) " "))))
      ((equal c ":webstatus") (wc-status))
      (else (list 'unknown c)))))

(set *extra-save-hook* (l-append *extra-save-hook* (list (lambda (fd) (wc-write-state fd)))))
(set *extra-load-reset* (l-append *extra-load-reset* (list (lambda () (wc-reset-state)))))
(set *extra-after-load* (l-append *extra-after-load* (list (lambda () (wc-after-load)))))
(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (wc-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *wc-prev-repl-hook*)
              ((car *wc-prev-repl-hook*) toks)
            r)
          r)))))
