;;; G-WEB-DIALOG-CONV driver: actual DLM REPL stdin; all learning/dialogue in DLM.
(emit "WD-READY" (dlm 'status))
(emit "WD-OUT" (dlm 'repl))
(emit "WD-STATUS" (wd-status))
(emit "WD-METRICS" (wd-metrics))
