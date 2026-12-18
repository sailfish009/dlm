;;; 0526 음성: 호스트명 불일치(wrong.local vs cert CN=maru-test) -> TLS 실패, 사실 0
(emit "DW-SRV" (mb-dns-server 2130706433 15353))
(emit "DW-FETCH" (dlm 'https-host "wrong.local" 4443 "/data/tls/sentences.txt" 1))
(emit "DW-STATUS" (dlm 'status))
(emit "DW-SRC" (l-len pv-sources))
