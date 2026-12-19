;;; lang_deduce.l — dlm 0.0568: deductive language-rule filling where the
;;; mechanical parser/generator is insufficient.
;;; Patterns contain placeholders (numbers), literals (strings), optional
;;; literals (opt "tok"), and literal alternatives (alt "a" "b").
;;; Positives are generalized by least-general generalization; negatives are
;;; constraints and can retract matching rules/positive observations.

(define pv-dl-rules ())
(define pv-dl-pos ())
(define pv-dl-neg ())
(define pv-dl-mode 1)
(define pv-dl-revisions 0)
(define *dl-prev-repl-hook* *extra-repl-hook*)

(define-function ld-pat-key-str (p out)
  (if (not (pair? p)) out
      (let ((e (car p)))
        (cond
          ((string? e) (ld-pat-key-str (cdr p) (concat-strings out "s" e ";")))
          ((symbol? e) (ld-pat-key-str (cdr p) (concat-strings out "y" (symbol->string e) ";")))
          ((pair? e) (ld-pat-key-str (cdr p) (concat-strings out "p" (ld-pat-key-str e "") ";")))
          (else (ld-pat-key-str (cdr p) (concat-strings out "a" (number->string e) ";")))))))

(define-function ld-key (pred arity pat)
  (bc-fnv1a (concat-strings (symbol->string pred) "|" (number->string arity) "|"
                            (ld-pat-key-str pat ""))))

(define-function ld-member (x xs)
  (if (not (pair? xs)) false
      (if (equal x (car xs)) true (ld-member x (cdr xs)))))

(define-function ld-lgg (p1 p2)
  (cond
    ((and (not (pair? p1)) (not (pair? p2))) ())
    ((or (not (pair? p1)) (not (pair? p2))) ())
    ((equal (car p1) (car p2)) (cons (car p1) (ld-lgg (cdr p1) (cdr p2))))
    ((and (string? (car p1)) (string? (car p2)))
     (cond
       ((ld-member (car p1) (cdr p2))
        (cons (list 'opt (car p2)) (ld-lgg p1 (cdr p2))))
       ((ld-member (car p2) (cdr p1))
        (cons (list 'opt (car p1)) (ld-lgg (cdr p1) p2)))
       (else
        (cons (list 'alt (car p1) (car p2)) (ld-lgg (cdr p1) (cdr p2))))))
    (else ())))

(define-function ld-match (pat toks binds)
  (cond
    ((not (pair? pat)) (if (not (pair? toks)) (list 'ok binds) ()))
    ((pair? (car pat))
     (let ((e (car pat)))
       (cond
         ((equal (car e) 'opt)
          (if (and (pair? toks) (equal (car toks) (car (cdr e))))
              (let ((r (ld-match (cdr pat) (cdr toks) binds)))
                (if (pair? r) r (ld-match (cdr pat) toks binds)))
              (ld-match (cdr pat) toks binds)))
         ((equal (car e) 'alt)
          (if (and (pair? toks) (ld-member (car toks) (cdr e)))
              (ld-match (cdr pat) (cdr toks) binds)
              ()))
         (else ()))))
    ((not (pair? toks)) ())
    ((string? (car pat))
     (if (equal (car pat) (car toks))
         (ld-match (cdr pat) (cdr toks) binds)
         ()))
    (else
     (ld-match (cdr pat) (cdr toks)
               (cons (list (car pat) (car toks)) binds)))))

(define-function ld-bindings->args (binds n acc)
  (if (= n 0) acc
      (let ((hit ()))
        (let ((cur binds))
          (while (and (pair? cur) (not (pair? hit)))
            (if (= (car (car cur)) (- n 1)) (set hit (car cur)))
            (set cur (cdr cur))))
        (ld-bindings->args binds (- n 1)
          (if (pair? hit) (cons (car (cdr hit)) acc) (cons "" acc))))))

(define-function ld-rule-parse (rule sentence)
  (let* ((pat (l-nth rule 3))
         (toks (os-nt sentence))
         (r (ld-match pat toks ())))
    (if (not (pair? r))
        ()
        (l-atom (l-nth rule 1)
                (ld-bindings->args (car (cdr r)) (l-nth rule 2) ())))))

(define-function ld-render (pat args acc)
  (if (not (pair? pat)) acc
      (let ((e (car pat)))
        (let ((txt (cond
                     ((string? e) e)
                     ((pair? e)
                      (cond
                        ((equal (car e) 'opt) "")
                        ((equal (car e) 'alt) (car (cdr e)))
                        (else "")))
                     (else (web-term-str (lang-get-nth args e))))))
          (if (equal txt "")
              (ld-render (cdr pat) args acc)
              (ld-render (cdr pat) args
                         (if (equal acc "") txt (concat-strings acc " " txt))))))))

(define-function ld-rule-gen (rule args)
  (concat-strings (ld-render (l-nth rule 3) args "") "."))

(define-function ld-rule-for (pred arity)
  (let ((cur pv-dl-rules) (hit ()))
    (while (and (pair? cur) (not (pair? hit)))
      (if (and (equal (l-nth (car cur) 1) pred) (= (l-nth (car cur) 2) arity))
          (set hit (car cur)))
      (set cur (cdr cur)))
    hit))

(define-function ld-replace-rule (rule cur acc)
  (if (not (pair? cur))
      (l-append acc (list rule))
      (if (and (equal (l-nth (car cur) 1) (l-nth rule 1))
               (= (l-nth (car cur) 2) (l-nth rule 2)))
          (l-append (l-append acc (list rule)) (cdr cur))
          (ld-replace-rule rule (cdr cur) (l-append acc (list (car cur)))))))

(define-function ld-pos-ok (cur rule)
  (if (not (pair? cur)) true
      (let ((e (car cur)))
        (if (and (equal (l-nth e 0) (l-nth rule 1))
                 (= (l-nth e 1) (l-nth rule 2)))
            (let* ((atom (l-nth e 2))
                   (sent (l-nth e 3))
                   (p (ld-rule-parse rule sent)))
              (if (not (equal p atom))
                  false
                  (let ((gen (ld-rule-gen rule (l-args atom))))
                    (if (equal (ld-rule-parse rule gen) atom)
                        (ld-pos-ok (cdr cur) rule)
                        false))))
            (ld-pos-ok (cdr cur) rule)))))

(define-function ld-neg-ok (cur rule)
  (if (not (pair? cur)) true
      (if (pair? (ld-rule-parse rule (car cur)))
          false
          (ld-neg-ok (cdr cur) rule))))

(define-function ld-rule-valid? (rule)
  (and (ld-pos-ok pv-dl-pos rule) (ld-neg-ok pv-dl-neg rule)))

(define-function ld-learn-pos (pred args atom sentence)
  (let* ((arity (l-len args))
         (skel (lang-induce atom sentence)))
    (if (not (pair? skel))
        (list 'dlpos 'invalid 'skeleton)
        (do
          (set pv-dl-pos (l-append pv-dl-pos (list (list pred arity atom sentence))))
          (let* ((old (ld-rule-for pred arity))
                 (pat (cond
                        ((= pv-dl-mode 0) skel)
                        ((not (pair? old)) skel)
                        (else
                         (let ((parsed (ld-rule-parse old sentence)))
                           (if (equal parsed atom)
                               (l-nth old 3)
                               (ld-lgg (l-nth old 3) skel)))))))
            (if (not (pair? pat))
                (list 'dlpos 'invalid 'generalize)
                (let* ((key (ld-key pred arity pat))
                       (rule (list key pred arity pat 65536 1 1)))
                  (if (or (= pv-dl-mode 0) (ld-rule-valid? rule))
                      (do
                        (set pv-dl-rules (ld-replace-rule rule pv-dl-rules ()))
                        (list 'dlpos 'learned (ld-key pred arity pat)
                              'pattern (ld-pat-key-str pat "")))
                      (list 'dlpos 'rejected 'consistency)))))))))

(define-function ld-retract-rules (cur sentence kept retracted)
  (if (not (pair? cur))
      (list kept retracted)
      (if (pair? (ld-rule-parse (car cur) sentence))
          (do
            (emit "LANGDL-RETRACT" (l-nth (car cur) 0))
            (ld-retract-rules (cdr cur) sentence kept (+ retracted 1)))
          (ld-retract-rules (cdr cur) sentence (l-append kept (list (car cur))) retracted))))

(define-function ld-remove-pos (cur sentence kept removed)
  (if (not (pair? cur))
      (list kept removed)
      (if (equal (l-nth (car cur) 3) sentence)
          (ld-remove-pos (cdr cur) sentence kept (+ removed 1))
          (ld-remove-pos (cdr cur) sentence (l-append kept (list (car cur))) removed))))

(define-function ld-handle-neg (sentence)
  (do
    (set pv-dl-neg (l-append pv-dl-neg (list sentence)))
    (let* ((r (ld-retract-rules pv-dl-rules sentence () 0))
           (rules (car r)) (ret (car (cdr r)))
           (p (ld-remove-pos pv-dl-pos sentence () 0))
           (pos (car p)) (prem (car (cdr p))))
      (set pv-dl-rules rules)
      (set pv-dl-pos pos)
      (if (or (> ret 0) (> prem 0))
          (set pv-dl-revisions (+ pv-dl-revisions 1)))
      (emit "LANGDL-NEG" (list 'retracted ret 'pos-removed prem))
      (list 'dlneg 'retracted ret 'pos-removed prem 'revisions pv-dl-revisions))))

(define-function ld-parse-rules (cur sentence)
  (if (not (pair? cur)) ()
      (let ((a (ld-rule-parse (car cur) sentence)))
        (if (pair? a) a (ld-parse-rules (cdr cur) sentence)))))

(define-function ld-parse-cmd (sentence)
  (let ((a (ld-parse-rules pv-dl-rules sentence)))
    (if (pair? a)
        (list 'dlparse 'learned (web-atom-str a))
        (let ((tm (os-term (os-nt sentence))))
          (if (and (pair? tm) (pair? (car tm)))
              (list 'dlparse 'mechanical (web-atom-str (car (car tm))))
              (list 'dlparse 'abstain "none"))))))

(define-function ld-status ()
  (list 'dlstatus 'rules (l-len pv-dl-rules) 'pos (l-len pv-dl-pos)
        'neg (l-len pv-dl-neg) 'rev pv-dl-revisions 'mode pv-dl-mode))

(define-function ld-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":dlmode")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":dlmode 0|1")
           (let ((v (car (cdr toks))))
             (if (equal v "0") (set pv-dl-mode 0) (set pv-dl-mode 1))
             (list 'dlmode pv-dl-mode))))
      ((equal c ":dlpos")
       (if (< (l-len toks) 5) (list 'error 'usage ":dlpos PRED A1 A2 SENTENCE...")
           (let* ((pred (string->symbol (car (cdr toks))))
                  (a1 (car (cdr (cdr toks))))
                  (a2 (car (cdr (cdr (cdr toks)))))
                  (sent (lang-join-tokens (cdr (cdr (cdr (cdr toks)))) " "))
                  (atom (l-atom pred (list a1 a2))))
             (ld-learn-pos pred (list a1 a2) atom sent))))
      ((equal c ":dlneg")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":dlneg SENTENCE...")
           (ld-handle-neg (lang-join-tokens (cdr toks) " "))))
      ((equal c ":dlparse")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":dlparse SENTENCE...")
           (ld-parse-cmd (lang-join-tokens (cdr toks) " "))))
      ((equal c ":dlsay")
       (if (< (l-len toks) 4) (list 'error 'usage ":dlsay PRED A1 A2")
           (let* ((pred (string->symbol (car (cdr toks))))
                  (a1 (car (cdr (cdr toks))))
                  (a2 (car (cdr (cdr (cdr toks)))))
                  (args (list a1 a2))
                  (rule (ld-rule-for pred 2)))
             (if (pair? rule)
                 (list 'dlsay (ld-rule-gen rule args))
                 (list 'dlsay (web-say-atom (l-atom pred args)))))))
      ((equal c ":dlstatus") (ld-status))
      (else (list 'unknown c)))))

(define-function ld-write-state (fd)
  (wstr "(set pv-dl-mode " fd 0) (wstr (number->string pv-dl-mode) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-dl-revisions " fd 0) (wstr (number->string pv-dl-revisions) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-dl-rules " fd 0) (ax-write-val pv-dl-rules fd) (wstr ")\n" fd 0)
  (wstr "(set pv-dl-pos " fd 0) (ax-write-val pv-dl-pos fd) (wstr ")\n" fd 0)
  (wstr "(set pv-dl-neg " fd 0) (ax-write-val pv-dl-neg fd) (wstr ")\n" fd 0)
  'ok)

(define-function ld-reset-state ()
  (set pv-dl-rules ()) (set pv-dl-pos ()) (set pv-dl-neg ())
  (set pv-dl-mode 1) (set pv-dl-revisions 0))

(set *extra-save-hook* (l-append *extra-save-hook* (list (lambda (fd) (ld-write-state fd)))))
(set *extra-load-reset* (l-append *extra-load-reset* (list (lambda () (ld-reset-state)))))
(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (ld-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *dl-prev-repl-hook*)
              ((car *dl-prev-repl-hook*) toks)
              r)
          r)))))
