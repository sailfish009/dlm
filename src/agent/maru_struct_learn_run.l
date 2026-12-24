;;; G-MARU-STRUCT-LEARN driver: actual DLM REPL stdin.
(emit "MSL-READY" (dlm 'status))
(emit "MSL-OUT" (dlm 'repl))
(emit "MSL-STATUS" (msl-status))
