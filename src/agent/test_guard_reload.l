;;; guard 는 발화에서 복원된다: 새 세션에서 예외가 그대로 작동해야 한다.
(emit "GR-LOAD" (dlm 'load "out/guard_store.txt"))
(emit "GR-EXC" (dlm 'holds "can" "bob" "read" "budget"))
(emit "GR-GUARDS" (l-len pv-sguards))
