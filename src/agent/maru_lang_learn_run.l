;;; G-MARU-LANG-LEARN driver: actual DLM REPL stdin.
(emit "MLL-READY" (dlm 'status))
(emit "MLL-OUT" (dlm 'repl))
(emit "MLL-STATUS" (mll-status))
