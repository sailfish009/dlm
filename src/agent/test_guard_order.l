;;; 역순 guard: 예외 술어가 이미 규칙 머리에 있으면 계층화 위반으로 거부한다.
(emit "GA-BLOCKRULE" (dlm 'ingest "t0" (list "if" "someone" "can" "read" "report" "then" "someone" "is" "blocked")))
(emit "GA-BUDGETRULE" (dlm 'ingest "t1" (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")))
(emit "GA-FACT" (dlm 'ingest "t2" (list "bob" "can" "read" "summary")))
(emit "GA-PRE" (dlm 'holds "can" "bob" "read" "budget"))
(emit "GA-GUARD" (dlm 'ingest "t3" (list "someone" "can" "read" "budget" "unless" "someone" "is" "blocked")))
(emit "GA-GUARDS" (l-len pv-sguards))
(emit "GA-POST" (dlm 'holds "can" "bob" "read" "budget"))
