;;; G-WEB-SCALE-LADDER driver: actual DLM REPL stdin stream.
(emit "SCALE-READY" (dlm 'status))
(emit "SCALE-OUT" (dlm 'repl))
(emit "SCALE-STATUS" (scale-status))
