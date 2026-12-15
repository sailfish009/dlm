;;; 수용률 측정: 같은 서버에서 4개 문서를 받아 줄/수용/기권/원자 수를 기록한다.
(emit "A-VOCAB" (dlm 'https 2130706433 4443 "/data/www/vocab.txt"))
(emit "A-PROSE" (dlm 'https 2130706433 4443 "/data/www/prose.txt"))
(emit "A-HTML"  (dlm 'https 2130706433 4443 "/data/www/html.txt"))
(emit "A-MIXED" (dlm 'https 2130706433 4443 "/data/www/mixed.txt"))
(emit "A-HOLDS" (dlm 'holds "can" "alice" "read" "report"))
