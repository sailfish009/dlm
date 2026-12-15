;;; 영문 문장 REPL: 표준입력 한 줄 = 한 문장. EOF(빈 줄 끝) 에서 종료하고 상태를 보고한다.
(emit "DLM-READY" (dlm 'status))
(emit "REPL" (dlm 'repl))
(emit "STATE" (dlm 'status))
(emit "PROHIBITIONS" (l-len (dlm 'negs)))
(emit "GUARDS" (l-len pv-sguards))
