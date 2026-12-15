;;; 0500: 세 표면의 공존과 간섭. 워크로드 행렬은 tools/measure_synergy.py 가 잰다.
;;; P4 간섭: match 패턴 자리의 [...] 는 리더가 먼저 펼치므로 리터럴 리스트 패턴이 된다.
(define-function pp (x) (match [a b] x true false))
(emit "SYN-PAT-ARC-1" (pp (list 'a 'b)))
(emit "SYN-PAT-ARC-2" (pp (list 1 2)))
;;; 공존: 한 함수 안에 절 표면 + 패턴 + Arc 람다
(define-function syn-clause ()
  (clause (l-atom 'p (list 'X 'Y)) <- (l-atom 'q (list 'X 'Y))))
(define-function syn-pattern (t)
  (match (rule H B) t (and (l-atom? H) (l-list? B)) false))
(define-function syn-arc (xs) (l-filter [l-term? _] xs))
(emit "SYN-CLAUSE" (syn-clause))
(emit "SYN-PATTERN" (list (syn-pattern (l-rule (l-atom 'p ()) ())) (syn-pattern (list 1))))
(emit "SYN-ARC" (syn-arc (list (l-var 'a) "x" (l-atom 'p ()))))
;;; 중첩 [...] 와 match _ 의 공존(충돌 없음)
(emit "SYN-NEST" (l-map [l-map [> _ 1] _] (list (list 1 2) (list 0 3))))
(emit "SYN-MATCH-IN-ARC" (l-map [match (var N) _ (symbol? N) false] (list (l-var 'a) '(foo))))
