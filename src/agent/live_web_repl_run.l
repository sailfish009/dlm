;;; G-LIVE-BASELINE Web arm: live Maru HTTPS via actual DLM REPL stdin.
(emit "LIVE-WEB-READY" (dlm 'status))
(emit "LIVE-WEB-OUT" (dlm 'repl))
(emit "LIVE-WEB-PROV" (l-len pv-prov))
(emit "LIVE-WEB-OBS" (l-len pv-obs))
(emit "LIVE-WEB-PROV-LINES" pv-prov)
