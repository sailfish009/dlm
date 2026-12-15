;; 새 프로세스 복원 + 재호출 멱등성
(emit "LOAD1" (dlm 'load "/tmp/agent_state.sexp"))
(emit "S1" (list 'atoms (dlm 'close) 'rules (l-len pv-rules) 'gp_ac (dlm 'has "grandparent" "a" "c")))
(emit "LOAD2" (dlm 'load "/tmp/agent_state.sexp"))
(emit "S2" (list 'atoms (dlm 'close) 'rules (l-len pv-rules) 'gp_ac (dlm 'has "grandparent" "a" "c")))
(emit "TAGS" pv-admitted)
