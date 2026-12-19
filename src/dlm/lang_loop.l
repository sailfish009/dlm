;;; lang_loop.l — dlm 0.0567: REPL language understanding/generation acquisition loop.
;;; Mechanical Maru open_sem tokenization + kernel-seeded atoms; DLM probes an
;;; atom with no surface template, learns a content-keyed pattern from the
;;; human reply, self-tests generate/parse roundtrip, and probes the next atom.

(define pv-lang-templates ())
(define pv-lang-pending ())
(define pv-lang-probing 0)
(define pv-lang-rounds 0)
(define pv-lang-seed-n 0)
(define *lang-prev-repl-hook* *extra-repl-hook*)

(define-function lang-join-tokens (toks sep)
  (if (not (pair? toks)) ""
      (if (pair? (cdr toks))
          (concat-strings (car toks) (concat-strings sep (lang-join-tokens (cdr toks) sep)))
          (car toks))))

(define-function lang-get-nth (xs n)
  (if (= n 0) (car xs) (lang-get-nth (cdr xs) (- n 1))))

(define-function lang-pattern-str (p out)
  (if (not (pair? p)) out
      (lang-pattern-str (cdr p)
        (concat-strings out
          (if (string? (car p))
              (concat-strings "s" (car p) ";")
              (concat-strings "a" (number->string (car p)) ";"))))))

(define-function lang-key (pred arity pattern)
  (bc-fnv1a (concat-strings (symbol->string pred) "|" (number->string arity) "|"
                            (lang-pattern-str pattern ""))))

(define-function lang-tmpl-for (pred arity)
  (let ((cur pv-lang-templates) (hit ()))
    (while (and (pair? cur) (not (pair? hit)))
      (if (and (equal (l-nth (car cur) 1) pred) (= (l-nth (car cur) 2) arity))
          (set hit (car cur)))
      (set cur (cdr cur)))
    hit))

(define-function lang-replace-tmpl (pred arity rec cur acc)
  (if (not (pair? cur))
      (l-append acc (list rec))
      (if (and (equal (l-nth (car cur) 1) pred) (= (l-nth (car cur) 2) arity))
          (l-append (l-append acc (list rec)) (cdr cur))
          (lang-replace-tmpl pred arity rec (cdr cur) (l-append acc (list (car cur)))))))

(define-function lang-positions (args toks j acc)
  (cond
    ((not (pair? args)) acc)
    ((not (pair? toks)) ())
    ((equal (car args) (car toks))
     (lang-positions (cdr args) (cdr toks) (+ j 1) (l-append acc (list j))))
    (else (lang-positions args (cdr toks) (+ j 1) acc))))

(define-function lang-build-pattern (tokens positions j argi out)
  (if (not (pair? tokens)) out
      (if (and (pair? positions) (= j (car positions)))
          (lang-build-pattern (cdr tokens) (cdr positions) (+ j 1) (+ argi 1)
                              (l-append out (list argi)))
          (lang-build-pattern (cdr tokens) positions (+ j 1) argi
                              (l-append out (list (car tokens)))))))

(define-function lang-induce (atom sentence)
  (let* ((args (l-args atom))
         (toks (os-nt sentence))
         (pos (lang-positions args toks 0 ())))
    (if (or (not (pair? args)) (not (= (l-len pos) (l-len args))))
        ()
        (lang-build-pattern toks pos 0 0 ()))))

(define-function lang-learn! (atom sentence)
  (let* ((pred (l-pred atom))
         (arity (l-len (l-args atom)))
         (pat (lang-induce atom sentence)))
    (if (not (pair? pat)) ()
        (let* ((key (lang-key pred arity pat))
               (rec (list key pred arity pat 65536 1 1)))
          (set pv-lang-templates (lang-replace-tmpl pred arity rec pv-lang-templates ()))
          (set pv-lang-rounds (+ pv-lang-rounds 1))
          rec))))

(define-function lang-render-pattern (p args acc)
  (if (not (pair? p)) acc
      (let* ((e (car p))
             (txt (if (string? e) e (web-term-str (lang-get-nth args e)))))
        (lang-render-pattern (cdr p) args
          (if (equal acc "") txt (concat-strings acc " " txt))))))

(define-function lang-say-atom (atom)
  (let ((tmpl (lang-tmpl-for (l-pred atom) (l-len (l-args atom)))))
    (if (not (pair? tmpl))
        (web-say-atom atom)
        (concat-strings (lang-render-pattern (l-nth tmpl 3) (l-args atom) "") "."))))

(define-function lang-match-pattern (p toks acc)
  (cond
    ((and (not (pair? p)) (not (pair? toks))) acc)
    ((or (not (pair? p)) (not (pair? toks))) ())
    ((string? (car p))
     (if (equal (car p) (car toks)) (lang-match-pattern (cdr p) (cdr toks) acc) ()))
    (else
     (lang-match-pattern (cdr p) (cdr toks)
       (l-append acc (list (list (car p) (car toks))))))))

(define-function lang-bindings->args (bindings n acc)
  (if (= n 0) acc
      (let ((hit ()))
        (let ((cur bindings))
          (while (and (pair? cur) (not (pair? hit)))
            (if (= (car (car cur)) (- n 1)) (set hit (car cur)))
            (set cur (cdr cur))))
        (lang-bindings->args bindings (- n 1)
          (if (pair? hit) (cons (car (cdr hit)) acc) (cons "" acc))))))

(define-function lang-parse-loop (templates toks)
  (if (not (pair? templates)) ()
      (let* ((tm (car templates))
             (b (lang-match-pattern (l-nth tm 3) toks ())))
        (if (not (pair? b))
            (lang-parse-loop (cdr templates) toks)
            (let ((n (l-nth tm 2)))
              (l-atom (l-nth tm 1) (lang-bindings->args b n ())))))))

(define-function lang-parse-learned (sentence)
  (lang-parse-loop pv-lang-templates (os-nt sentence)))

(define-function lang-understand (sentence)
  (let ((a (lang-parse-learned sentence)))
    (if (pair? a)
        (list 'learned a)
        (let ((tm (os-term (os-nt sentence))))
          (if (and (pair? tm) (pair? (car tm)))
              (list 'mechanical (car (car tm)))
              (list 'abstain 'no-parse))))))

(define-function lang-parse-line (sentence)
  (let ((r (lang-understand sentence)))
    (cond
      ((equal (car r) 'learned)
       (list 'langparse 'learned (web-atom-str (car (cdr r)))))
      ((equal (car r) 'mechanical)
       (list 'langparse 'mechanical (web-atom-str (car (cdr r)))))
      (else (list 'langparse 'abstain "none")))))

(define-function lang-self-test-loop (cur ok total)
  (if (not (pair? cur)) (list ok total)
      (let* ((atom (l-nth (car cur) 0))
             (tmpl (lang-tmpl-for (l-pred atom) (l-len (l-args atom)))))
        (if (not (pair? tmpl))
            (lang-self-test-loop (cdr cur) ok total)
            (let* ((s (lang-say-atom atom))
                   (back (lang-parse-learned s))
                   (good (equal back atom)))
              (lang-self-test-loop (cdr cur)
                                   (if good (+ ok 1) ok)
                                   (+ total 1)))))))

(define-function lang-self-test ()
  (lang-self-test-loop pv-obs 0 0))

(define-function lang-seed-atom (fact i)
  (let ((a (l-atom (l-nth fact 0) (cdr fact))))
    (set pv-sfacts
         (l-append pv-sfacts
                   (list (l-fact (concat-strings "ls" (number->string i)) a))))
    (set pv-obs (l-append pv-obs (list (list a "langseed" "seed"))))))

(define-function lang-seed-loop (facts i)
  (if (not (pair? facts)) true
      (do (lang-seed-atom (car facts) i)
          (lang-seed-loop (cdr facts) (+ i 1)))))

(define-function lang-seed! (facts)
  (set pv-lang-seed-n 0)
  (lang-seed-loop facts 0))

(define-function lang-unknown-scan (cur)
  (if (not (pair? cur)) ()
      (let* ((a (l-nth (car cur) 0))
             (tm (lang-tmpl-for (l-pred a) (l-len (l-args a)))))
        (if (pair? tm) (lang-unknown-scan (cdr cur)) a))))

(define-function lang-probe-next ()
  (let ((a (lang-unknown-scan pv-obs)))
    (if (not (pair? a))
        (do (set pv-lang-pending ())
            (set pv-lang-probing 0)
            (emit "LANG-DONE" (list 'learned pv-lang-rounds 'templates (l-len pv-lang-templates)))
            (list 'lang-done pv-lang-rounds))
        (do (set pv-lang-pending a)
            (emit "LANG-PROBE" (web-atom-str a))
            (list 'lang-probe (web-atom-str a))))))

(define-function lang-input (line toks)
  (if (or (not (pair? pv-lang-pending))
          (not (pair? toks))
          (meta-token? (car toks)))
      ()
      (let* ((atom pv-lang-pending)
             (rec (lang-learn! atom line)))
        (if (not (pair? rec))
            (do (emit "LANG-REJECT" (web-atom-str atom))
                (set pv-lang-pending ())
                (if (= pv-lang-probing 1) (lang-probe-next) ())
                (list 'lang-reject (web-atom-str atom)))
            (let ((st (lang-self-test)))
              (emit "LANG-LEARN" (list (web-atom-str atom) (l-nth rec 0) (l-nth rec 3)))
              (emit "LANG-SELFTEST" st)
              (set pv-lang-pending ())
              (if (= pv-lang-probing 1) (lang-probe-next) ())
              (list 'lang-learn (web-atom-str atom)))))))

(define-function lang-status ()
  (list 'langstatus 'rounds pv-lang-rounds 'templates (l-len pv-lang-templates)
        'pending (if (pair? pv-lang-pending) (web-atom-str pv-lang-pending) "")))

(define-function lang-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":langloop")
       (if (not (pair? (cdr toks)))
           (do (set pv-lang-probing 1) (lang-probe-next))
           (do (set pv-lang-probing 1) (lang-probe-next))))
      ((equal c ":langstatus") (lang-status))
      ((equal c ":langparse")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":langparse SENTENCE...")
           (lang-parse-line (lang-join-tokens (cdr toks) " "))))
      ((equal c ":langsay")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":langsay PRED ARG...")
           (let ((pred (string->symbol (car (cdr toks)))))
             (list 'langsay (lang-say-atom (l-atom pred (cdr (cdr toks))))))))
      ((equal c ":langselftest") (lang-self-test))
      (else (list 'unknown c)))))

(define-function lang-write-state (fd)
  (wstr "(set pv-lang-rounds " fd 0)
  (wstr (number->string pv-lang-rounds) fd 0)
  (wstr ")\n(set pv-lang-templates " fd 0)
  (ax-write-val pv-lang-templates fd)
  (wstr ")\n" fd 0)
  'ok)

(define-function lang-reset-state ()
  (set pv-lang-templates ()) (set pv-lang-pending ())
  (set pv-lang-rounds 0) (set pv-lang-probing 0))

;;; hooks: append state save/reset; wrap REPL command hook; install input hook
(set *extra-save-hook* (l-append *extra-save-hook* (list (lambda (fd) (lang-write-state fd)))))
(set *extra-load-reset* (l-append *extra-load-reset* (list (lambda () (lang-reset-state)))))
(set *extra-input-hook* (list (lambda (line toks) (lang-input line toks))))
(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (lang-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *lang-prev-repl-hook*)
              ((car *lang-prev-repl-hook*) toks)
              r)
          r)))))
