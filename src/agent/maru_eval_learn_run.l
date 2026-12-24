;;; G-MARU-EVAL-LEARN driver: actual DLM REPL stdin.
(emit "MSE-READY" (dlm 'status))
(emit "MSE-OUT" (dlm 'repl))
(emit "MSE-STATUS" (mse-status))
