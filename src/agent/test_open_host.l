;;; 0527: 로컬 DNS+HTTPS 로 실제 텍스트 파일을 받아 오픈 술어 관측으로 투입
(emit "OH-SRV" (mb-dns-server 2130706433 15353))
(emit "OH" (dlm 'https-open "maru-test" 4443 "/data/tls/open_sentences.txt"))
(emit "OH-SKY" (dlm 'holds "blue" "sky"))
(emit "OH-HAVE" (dlm 'holds "have" "birds" "wings"))
(emit "OH-CAN" (dlm 'holds "can" "cats" "climb"))
(emit "OH-BURN" (dlm 'holds "burn" "fire" "wood"))
(emit "OH-NEED" (dlm 'holds "need" "plants" "sunlight"))
(emit "OH-OBS" (dlm 'observations))
