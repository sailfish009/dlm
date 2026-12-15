;;; 세션 B: 저장된 문장을 재생하면 금지 목록까지 복원되어야 한다.
(emit "PB-LOAD" (dlm 'load "out/neg_store.txt"))
(emit "PB-NEGS" (l-len (dlm 'negs)))
(emit "PB-REJECT" (dlm 'ingest "t9" (list "carol" "can" "write" "report")))
(emit "PB-HOLDS" (dlm 'holds "can" "carol" "write" "report"))
(emit "PB-SAFE" (dlm 'holds "can" "bob" "read" "report"))
