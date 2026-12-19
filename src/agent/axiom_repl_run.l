;;; Headless REPL driver: stdin lines include :observe / :axiom commands.
(emit "AX-REPL-READY" (dlm 'status))
(emit "AX-REPL-OUT" (dlm 'repl))
(emit "AX-REPL-STATE" (dlm 'status))
(emit "AX-REPL-SUMM-G" (ax-summary (rule-of-tag "G")))
(emit "AX-REPL-SUMM-A2" (ax-summary (rule-of-tag "A2")))
(emit "AX-REPL-HOLDS" (has "grandparent" "a" "c"))
(emit "AX-REPL-LOG" (ax-log-count))
;;; Maru Lisp-REPL advantages: compiled rule closure + homoiconic un/eval roundtrip.
(define axgp (ax-compile-rule (rule-of-tag "G")))
(emit "AX-REPL-CLOSURE" (axgp (list "a" "c")))
(emit "AX-REPL-FORM-RT" (equal (eval (un (rule-of-tag "G"))) (rule-of-tag "G")))
