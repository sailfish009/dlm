;;; G-ADMIT-NEG 처리군: 대화 금지가 후보 규칙을 반례로 차단한다
(emit "AN-ON-MODE" (dlm 'negs-mode 1))
(emit "AN-ON-NEG" (dlm 'ingest "t0" (list "no" "one" "can" "write" "report")))
(emit "AN-ON-FACT" (dlm 'ingest "t1" (list "alice" "can" "read" "report")))
(emit "AN-ON-ADMIT" (admit-rule (l-rule (l-atom 'can (list "alice" "write" "report")) (list (l-atom 'can (list "alice" "read" "report"))))))
