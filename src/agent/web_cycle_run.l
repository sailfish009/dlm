;;; web_cycle_run.l — DLM REPL driver for recursive web self-supervision.
(emit "WC-READY" (wc-status))
(emit "WC-OUT" (dlm 'repl))
(emit "WC-STATUS" (wc-status))
