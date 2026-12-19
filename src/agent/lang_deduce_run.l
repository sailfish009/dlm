;;; G-DED-LANG driver: actual DLM REPL stdin loop, then report learned state.
(emit "LDL-READY" (dlm 'status))
(emit "LDL-OUT" (dlm 'repl))
(emit "LDL-STATUS" (ld-status))
