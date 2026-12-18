;;; 0518: HTML v2 — script/style 제거 + 엔티티 + 문장 분리
(emit "W-SCRIPT" (dlm 'https-strip 2130706433 4443 "/data/www/v2_script.txt"))
(emit "W-HIDDEN-READ" (dlm 'holds "can" "alice" "read" "report"))
(emit "W-HIDDEN-WRITE" (dlm 'holds "can" "alice" "write" "report"))
(emit "W-VISIBLE" (list (dlm 'holds "can" "carol" "read" "budget") (dlm 'holds "can" "bob" "read" "archive")
                        (dlm 'holds "blocked" "bob") (dlm 'holds "blocked" "alice")))
(emit "W-ONELINE" (dlm 'https-strip 2130706433 4443 "/data/www/v2_oneline.txt"))
(emit "W-SOURCES" (l-len pv-sources))
