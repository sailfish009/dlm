;;; G-SELFCODED-MARU-GATE synthesis driver: actual DLM REPL stdin.
(emit "SC-READY" (dlm 'status))
(emit "SC-OUT" (dlm 'repl))
(emit "SC-STATUS" (sc-status))
