;;; guard 철회: 철회된 guard 는 목록에서도 사라지고 예외도 해제된다.
(emit "GT-RULE" (dlm 'ingest "t0" (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")))
(emit "GT-FACT" (dlm 'ingest "t1" (list "bob" "can" "read" "summary")))
(emit "GT-GUARD" (dlm 'ingest "t2" (list "someone" "can" "read" "budget" "unless" "someone" "is" "blocked")))
(emit "GT-BLOCK" (dlm 'ingest "t3" (list "bob" "is" "blocked")))
(emit "GT-BEFORE" (list (l-len pv-sguards) (dlm 'holds "can" "bob" "read" "budget")))
(emit "GT-RET" (dlm 'retract-turn "t2"))
(emit "GT-AFTER-GUARDS" (l-len pv-sguards))
(emit "GT-AFTER-BUDGET" (dlm 'holds "can" "bob" "read" "budget"))
