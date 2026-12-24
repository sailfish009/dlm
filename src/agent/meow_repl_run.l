;;; meow_repl_run.l — actual DLM REPL stdin driver for REPL-native MeowLLM learner.
(emit "MEOW-READY" (md-status))
(emit "MEOW-OUT" (dlm 'repl))
(emit "MEOW-STATUS" (md-status))
