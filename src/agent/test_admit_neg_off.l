;;; G-ADMIT-NEG 대조군: 같은 후보가 금지 없이는 채택된다
(emit "AN-OFF-MODE" (dlm 'negs-mode 0))
(emit "AN-OFF-FACT" (dlm 'ingest "t1" (list "alice" "can" "read" "report")))
(emit "AN-OFF-ADMIT" (admit-rule (l-rule (l-atom 'can (list "alice" "write" "report")) (list (l-atom 'can (list "alice" "read" "report"))))))
