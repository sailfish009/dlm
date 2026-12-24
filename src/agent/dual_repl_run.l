;;; dual_repl_run.l — DLM REPL driver for dual NL + Maru Lisp bridge.
(emit "DUAL-READY" (dual-status))
(emit "DUAL-OUT" (dlm 'repl))
(emit "DUAL-STATUS" (dual-status))
