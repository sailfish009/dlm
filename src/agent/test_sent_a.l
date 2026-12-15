;; 세션 A: 문장 3건 수용(1건 기권) + 저장
(dlm 'ingest "t1" (list "alice" "can" "read" "report"))
(dlm 'ingest "t2" (list "bob" "can" "read" "report"))
(dlm 'ingest "t3" (list "if" "someone" "can" "read" "report" "then" "someone" "can" "read" "summary"))
(dlm 'ingest "t4" (list "report" "read" "can" "alice"))
(emit "A-STATUS" (dlm 'status))
(emit "A-SAVE" (dlm 'save "/tmp/sent_state.sexp"))
