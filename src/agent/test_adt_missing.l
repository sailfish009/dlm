;;; 의도적으로 exhaustiveness 위반 (DEDUCE-RESULT 에서 exhausted 누락) — 로드 실패해야 한다
(define-function bad-status (q)
  (match-data DEDUCE-RESULT q
    ((ok p) "ok")
    ((no-match) "no-match")
    ((invalid w) "invalid")))
(emit "ADT-SHOULD-NOT-RUN" (bad-status (list 'ok 1)))
