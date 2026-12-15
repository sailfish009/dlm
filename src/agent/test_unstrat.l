;;; 계층화: 예외 술어를 머리로 하는 규칙은 기존 guard 폐포와 사이클을 만든다 -> 수용 거부.
(emit "US-GUARD" (dlm 'ingest "t0" (list "someone" "can" "read" "budget" "unless" "someone" "is" "blocked")))
(emit "US-OK" (dlm 'ingest "t1" (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")))
(emit "US-BAD" (dlm 'ingest "t2" (list "if" "someone" "can" "read" "report" "then" "someone" "is" "blocked")))
(emit "US-FACT" (dlm 'ingest "t3" (list "bob" "can" "read" "summary")))
(emit "US-EXC" (dlm 'holds "can" "bob" "read" "budget"))
