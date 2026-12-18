;;; 0527: 실제 웹 텍스트(Wikipedia 요약) -> 오픈 술어 관측 + provenance
(emit "NO" (dlm 'https-open "simple.wikipedia.org" 443 "/api/rest_v1/page/summary/Water"))
(emit "NO-Q" (dlm 'holds "compound" "water"))
(emit "NO-OBS" (l-len (dlm 'observations)))
(emit "NO-PROV" (dlm 'provenance))
