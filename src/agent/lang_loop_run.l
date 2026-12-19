;;; G-LANG-LOOP driver: seed kernel facts, run actual REPL stdin loop, report state.
(lang-seed! LANG-SEED-FACTS)
(emit "LANG-READY" (dlm 'status))
(emit "LANG-OUT" (dlm 'repl))
(emit "LANG-STATUS" (lang-status))
(emit "LANG-SELFTEST" (lang-self-test))
