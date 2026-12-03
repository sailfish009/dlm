;;; deep fixture — 통제 영어 조각 10문장(9 유효 + 1 변조). 라벨/정답은 python 오라클 참조.
(define *ds-sentences* (list
  (list "alice" "can" "read" "report")
  (list "bob" "can" "read" "report")
  (list "carol" "can" "read" "report")
  (list "alice" "is" "blocked")
  (list "bob" "is" "blocked")
  (list "if" "someone" "can" "read" "report" "then" "someone" "can" "read" "summary")
  (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")
  (list "someone" "can" "read" "budget" "unless" "someone" "is" "blocked")
  (list "no" "one" "can" "write" "report")
  (list "report" "read" "can" "alice")))
(define *ds-terms* (l-map ds-term *ds-sentences*))
