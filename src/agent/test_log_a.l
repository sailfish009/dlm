;;; 영속화 픽스처: html(태그제거) + v2_neg(금지/guard 포함) 조회 후 저장
(emit "P-F1" (dlm 'https-strip 2130706433 4443 "/data/www/v2_html.txt"))
(emit "P-F2" (dlm 'https 2130706433 4443 "/data/www/v2_neg.txt"))
(emit "P-S" (l-len pv-sentences))
(emit "P-NEGS" (l-len (dlm 'negs)))
(emit "P-GUARDS" (l-len pv-sguards))
(emit "P-SAVE" (dlm 'save "out/log_store.txt"))
