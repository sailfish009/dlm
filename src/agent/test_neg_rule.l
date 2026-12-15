;;; 규칙 경유 도출 우회 차단: 읽기 사실 + 추론 규칙으로 금지 원자를 도출하려는 시도
(emit "R-MODE" (dlm 'negs-mode 1))
(emit "R-NEG" (dlm 'ingest "t0" (list "no" "one" "can" "write" "report")))
(emit "R-FACT" (dlm 'ingest "t1" (list "alice" "can" "read" "report")))
(emit "R-RULE" (dlm 'ingest "t2" (list "if" "someone" "can" "read" "report" "then" "someone" "can" "write" "report")))
(emit "R-HOLDS" (dlm 'holds "can" "alice" "write" "report"))
