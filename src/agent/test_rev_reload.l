;;; 개정 후 저장 -> 새 세션에서 재생: 철회된 사실은 돌아오지 않고 금지는 유지된다
(emit "RR-LOAD" (dlm 'load "out/rev_store.txt"))
(emit "RR-NEGS" (l-len (dlm 'negs)))
(emit "RR-HOLDS" (dlm 'holds "can" "alice" "write" "report"))
(emit "RR-SENTS" (l-len pv-sentences))
