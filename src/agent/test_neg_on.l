;;; 처리군: 금지 게이트 ON -> 금지와 충돌하는 사실은 거부, 무관한 사실은 수용
(emit "N-ON-MODE" (dlm 'negs-mode 1))
(emit "N-ON-NEG" (dlm 'ingest "t0" (list "no" "one" "can" "write" "report")))
(emit "N-ON-NEGS" (l-len (dlm 'negs)))
(emit "N-ON-REJECT" (dlm 'ingest "t1" (list "alice" "can" "write" "report")))
(emit "N-ON-HOLDS" (dlm 'holds "can" "alice" "write" "report"))
(emit "N-ON-SAFE" (dlm 'ingest "t2" (list "bob" "can" "read" "report")))
