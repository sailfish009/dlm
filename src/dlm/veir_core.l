;;; veir_core.l — dlm v0.0675: thin DLM REPL adapter over Maru core
;;; `source/veir-ir.l` (maru_v0.0028). No parser/verifier/interpreter
;;; duplication here; DLM only formats REPL command results and hosts the
;;; proof/rewrite layers in veir_rewrite.l.

(define *veircmd-prev-repl-hook* *extra-repl-hook*)
(define pv-veir-certs ())

(define-function vcmd-load (path)
  (set pv-veir-certs ())
  (let ((r (veir-parse-file path)))
    (if (equal (car r) 'error)
        (concat-strings "irload|error|" (l-nth r 1))
      (concat-strings "irload|ok|" (number->string (vl-len pv-veir-functions)) "|"
        (number->string (vc-count-blocks pv-veir-functions)) "|"
        (number->string (vc-count-ops pv-veir-functions))))))

(define-function vcmd-run-str (fname args fuel)
  (let ((r (veir-run fname args fuel)))
    (cond
      ((equal (car r) 'ok)
       (let ((v (l-nth r 1)))
         (concat-strings "irrun|" fname "|ok|"
           (if (equal v 'void) "void" (number->string v)))))
      ((equal (car r) 'ub) (concat-strings "irrun|" fname "|ub|" (l-nth r 1)))
      ((equal (car r) 'fuel)
       (concat-strings "irrun|" fname "|fuel|" (number->string (l-nth r 1))))
      (else (concat-strings "irrun|" fname "|error|" (l-nth r 1))))))

(define-function vcmd-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":veirload")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":veirload PATH")
           (list 'irload (vcmd-load (car (cdr toks))))))
      ((equal c ":veirverify") (list 'irverify (veir-verify)))
      ((equal c ":veirprint")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":veirprint PATH")
           (list 'irprint
             (concat-strings (veir-print-file (car (cdr toks))) "|"
               (number->string (vl-len pv-veir-functions))))))
      ((equal c ":veirfold")
       (let ((r (veir-fold))) (list 'irfold (l-nth r 1))))
      ((equal c ":veirrun")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":veirrun FUNC ARG...")
           (list 'irrun
             (vcmd-run-str (car (cdr toks))
               (if (pair? (cdr (cdr toks))) (cdr (cdr toks)) ()) 1000))))
      ((equal c ":veirrunf")
       (if (not (and (pair? (cdr toks)) (pair? (cdr (cdr toks)))))
           (list 'error 'usage ":veirrunf FUNC FUEL ARG...")
           (list 'irrun
             (vcmd-run-str (car (cdr toks))
               (if (pair? (cdr (cdr (cdr toks)))) (cdr (cdr (cdr toks))) ())
               (vl-parse-int (car (cdr (cdr toks))))))))
      ((equal c ":veirstatus")
       (list 'irstatus
         (concat-strings (number->string (vl-len pv-veir-functions)) "|"
           (number->string (vc-count-blocks pv-veir-functions)) "|"
           (number->string (vc-count-ops pv-veir-functions)))))
      ((equal c ":veirreset")
       (begin (veir-reset) (set pv-veir-certs ()) (list 'irreset 'ok)))
      (else (list 'unknown c)))))

(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (vcmd-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *veircmd-prev-repl-hook*)
              ((car *veircmd-prev-repl-hook*) toks)
              r)
          r)))))
