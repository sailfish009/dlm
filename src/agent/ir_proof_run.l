;;; G-LLVM-SUBSET-PROOF-GRAPH driver: actual DLM REPL stdin.
(emit "IR-READY" (dlm 'status))
(emit "IR-OUT" (dlm 'repl))
(emit "IR-STATUS" (if (pair? pv-ir-status) pv-ir-status (list 'irstatus 'not-built)))
