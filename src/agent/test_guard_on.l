;;; guard(unless) 수용: 예외 상태가 성립하면 규칙 도출이 철회된다.
(emit "GU-RULE" (dlm 'ingest "t0" (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")))
(emit "GU-FACT" (dlm 'ingest "t1" (list "bob" "can" "read" "summary")))
(emit "GU-PRE" (dlm 'holds "can" "bob" "read" "budget"))
(emit "GU-GUARD" (dlm 'ingest "t2" (list "someone" "can" "read" "budget" "unless" "someone" "is" "blocked")))
(emit "GU-AFTER" (dlm 'holds "can" "bob" "read" "budget"))
(emit "GU-BLOCK" (dlm 'ingest "t3" (list "bob" "is" "blocked")))
(emit "GU-EXC" (dlm 'holds "can" "bob" "read" "budget"))
(emit "GU-SAVE" (dlm 'save "out/guard_store.txt"))
