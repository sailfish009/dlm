;;; 0526: 로컬 DNS(127.0.0.1:15353) -> 호스트명 maru-test -> SNI/Host/CA 검증
(emit "DH-SRV" (mb-dns-server 2130706433 15353))
(emit "DH-FETCH" (dlm 'https-host "maru-test" 4443 "/data/tls/sentences.txt" 1))
(emit "DH-ALICE" (dlm 'holds "can" "alice" "read" "report"))
(emit "DH-SRC" (l-len pv-sources))
(emit "DH-WRONG" (dlm 'https-host "wrong.local" 4443 "/data/tls/sentences.txt" 1))
(emit "DH-SRC2" (l-len pv-sources))
