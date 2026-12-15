;; 세션 B: 문장 재생으로 유도 상태 복원 + 세션 A 규칙 재사용
(emit "B-LOAD" (dlm 'load "/tmp/sent_state.sexp"))
(emit "B-STATUS" (dlm 'status))
(emit "B-FACT" (dlm 'holds "can" "bob" "read" "report"))
(emit "B-RULE" (dlm 'holds "can" "bob" "read" "summary"))
(emit "B-ABSENT" (dlm 'holds "can" "carol" "read" "summary"))
(emit "B-LOAD2" (dlm 'load "/tmp/sent_state.sexp"))
(emit "B-STATUS2" (dlm 'status))
(emit "B-SENTS" (l-len pv-sentences))
