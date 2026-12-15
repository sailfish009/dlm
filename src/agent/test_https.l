;;; HTTPS -> 문자열 -> 문장 투입. 서버는 로컬 s_server -WWW 가 data/tls/sentences.txt 를 제공.
(emit "HT-FETCH" (dlm 'https 2130706433 4443 "/data/tls/sentences.txt"))
(emit "HT-ALICE" (dlm 'holds "can" "alice" "read" "report"))
(emit "HT-BUDGET" (dlm 'holds "can" "bob" "read" "budget"))
(emit "HT-NEGS" (l-len (dlm 'negs)))
(emit "HT-STATUS" (dlm 'status))
