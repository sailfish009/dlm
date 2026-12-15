;;; 대조군: guard 문장이 없으면 예외 상태에서도 규칙 도출이 유지된다.
(emit "GO-RULE" (dlm 'ingest "t0" (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")))
(emit "GO-FACT" (dlm 'ingest "t1" (list "bob" "can" "read" "summary")))
(emit "GO-BLOCK" (dlm 'ingest "t3" (list "bob" "is" "blocked")))
(emit "GO-EXC" (dlm 'holds "can" "bob" "read" "budget"))
