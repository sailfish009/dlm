;;; G-WEB-PY2MARU driver: actual DLM REPL stdin.
(emit "WPM-READY" (dlm 'status))
(emit "WPM-OUT" (dlm 'repl))
(emit "WPM-STATUS" (wpm-status))
