;;; 0504: 분해 규칙 라이브러리(decomp.l + decomp_rules.l)가 deep_sem 과 같은 결과를 내는가
(define TS (list "alice can read report" "alice is blocked"
                 "if someone can read report then someone can read summary"
                 "someone can read budget unless someone is blocked"
                 "no one can write report"))
(define BAD (list "zzz can foo report" "alice can read" "if someone can read report"
                  "no one can write" "alice is foo" "alice can read report extra" ""))
(define-function dr-eq1 (s) (equal (ds-term (ds-tokens s)) (dr-term5 (ds-tokens s))))
(emit "DC-EQ" (l-map [dr-eq1 _] TS))
(emit "DC-BAD" (l-map [dr-eq1 _] BAD))
(emit "DC-ABS" (l-map [dr-term5 _] (l-map [ds-tokens _] BAD)))
(emit "DC-CERT-FACT" (dr-cert (ds-tokens "alice can read report")))
(emit "DC-CERT-RULE" (dr-cert (ds-tokens "if someone can read report then someone can read summary")))
(emit "DC-CERT-ABSTAIN" (dr-cert (ds-tokens "zzz can foo report")))
(emit "DC-RULES" (l-len *dr-rules*))
