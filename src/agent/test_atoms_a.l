;;; A: 태그 제거 경로로 v2_html 투입 후 폐포 원자 집합
(emit "A-FETCH" (dlm 'https-strip 2130706433 4443 "/data/www/v2_html.txt"))
(emit "A-ATOMS" (pv-closed))
