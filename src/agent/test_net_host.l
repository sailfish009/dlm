;;; 0526: 실제 호스트명 fetch — DNS 실해석 + 실제 CA(ISRG X1) 검증 + provenance
(emit "NET" (dlm 'https-host "raw.githubusercontent.com" 443 "/octocat/Hello-World/master/README" 0))
(emit "NET-SRC" pv-sources)
(emit "NET-PROV" (dlm 'provenance))
