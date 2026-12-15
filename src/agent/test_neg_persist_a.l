;;; 세션 A: 금지 문장 + 무관 사실을 수용하고 저장한다.
(emit "PA-MODE" (dlm 'negs-mode 1))
(emit "PA-NEG" (dlm 'ingest "t0" (list "no" "one" "can" "write" "report")))
(emit "PA-SAFE" (dlm 'ingest "t1" (list "bob" "can" "read" "report")))
(emit "PA-SAVE" (dlm 'save "out/neg_store.txt"))
