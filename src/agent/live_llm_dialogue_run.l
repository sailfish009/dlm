;;; G-LIVE-BASELINE LLM arm: actual LLM proxy dialogue via DLM REPL stdin.
(emit "LIVE-LLM-READY" (dlm 'status))
(emit "LIVE-LLM-OUT" (dlm 'repl))
(emit "LIVE-LLM-PROV" (l-len pv-prov))
(emit "LIVE-LLM-WARRANT" (l-len pv-warrant))
(emit "LIVE-LLM-STATUS" (dlm 'status))
