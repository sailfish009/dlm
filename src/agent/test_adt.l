;;; 0512: defdata + match-data — deduce 결과 4치 / stale 4치에 적용
(defdata COLOR (red 0) (green 1) (blue 2))
(define-function describe-color (c)
  (match-data COLOR c
    ((red) "R")
    ((green x) "G")
    ((blue x) "B")))
(emit "ADT-COLOR" (list (describe-color (list 'red)) (describe-color (list 'green 5)) (describe-color (list 'blue 7))))
(emit "ADT-DEDUCE" (l-map [deduce-status _]
  (list (list 'ok 'p) (list 'no-match) (list 'exhausted) (list 'invalid 'unstratified))))
(emit "ADT-REAL-DEDUCE"
  (deduce-status (deduce-query (list (l-fact "f0" (l-atom 'p (list "a")))) () (l-atom 'p (list "a")) 100)))
(emit "ADT-STALE" (l-map [stale-label _] (list () 'supported 'fact 'rule)))
