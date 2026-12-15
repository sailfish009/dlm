;;; 0491: 영장 등급 + 증명탐색 완전성.
;;; 주의: 규칙마다 변수 객체를 새로 만든다. Maru 는 변수를 값으로 비교하므로
;;; 규칙 간에 (list 'var 'w) 를 공유하면 서로 다른 변수가 하나로 붙는다(0491 D1).
(set pv-pairs (list (list "a" "b") (list "b" "c") (list "c" "d") (list "d" "e")))
(rebuild)
;;; P4a: parent 두 개로 증명되는 grandparent -> base
(emit "WR-ADMIT-1" (admit-rule pv-g))
(emit "WR-TIER-1" (warrant-of 2))
;;; P4b: grandparent 를 몸체에 쓰는 규칙 -> 이제 증명되고 chained
(define i1 (list 'var 'i1)) (define i2 (list 'var 'i2)) (define i3 (list 'var 'i3))
(define gg (l-rule (l-atom 'gg (list i1 i2))
                   (list (l-atom 'grandparent (list i1 i3)) (l-atom 'grandparent (list i3 i2)))))
(emit "WR-ADMIT-2" (admit-rule gg))
(emit "WR-TIER-2" (warrant-of 3))
(emit "WR-OP" (dlm 'warrant))
;;; P1 완전성: 폐포 원자 전부가 증명된다
(define RS (all-rules))
(define CL (atoms-of (pv-closure-with (all-facts) RS) ()))
(define OKN 0)
(list-do a CL (if (equal (car (deduce-query (all-facts) RS a 20000)) 'ok)
                  (set OKN (+ OKN 1)) (emit "WR-UNPROV" a)))
(emit "WR-GAP" (list OKN (l-len CL)))
;;; P2 건전성: gg(a e) 증명서가 커널 검사(p-proof-check)를 통과한다
(emit "WR-CERT" (deduce-proved (all-facts) RS (l-atom 'gg (list "a" "e")) 20000))
;;; 철회하면 영장 표는 비워진다(위치 인덱스)
(emit "WR-RETRACT" (retract-rule 'gg))
(emit "WR-AFTER-RETRACT" pv-warrant)
