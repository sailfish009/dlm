;;; stdin 한 줄 = 영문 문장. (dlm 'repl) 이 EOF 까지 읽어 수용한다.
(emit "REPL" (dlm 'repl))
(emit "REPL-H1" (dlm 'holds "can" "alice" "read" "report"))
(emit "REPL-H2" (dlm 'holds "can" "bob" "read" "budget"))
(emit "REPL-NEGS" (l-len (dlm 'negs)))
