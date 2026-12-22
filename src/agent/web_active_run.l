;;; G-ACTIVE-WEB-CURRICULUM driver: actual DLM REPL stdin.
(emit "WA-READY" (dlm 'status))
(emit "WA-OUT" (dlm 'repl))
(emit "WA-STATUS" (wa-status))
