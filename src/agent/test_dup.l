;;; 0489: 검증기 단일화 + 크래시 폐쇄 + 죽은 코드 제거
(define GOOD (l-rule (l-atom 'can (list "alice" "write" "report"))
                     (list (l-atom 'can (list "alice" "read" "report")))))
(define BAD  (list 'rule (l-atom 'can (list "alice" "write" "report")) 5))
(define BAD2 (list 'rule 'x (list 'y)))
(define IMPROPER (cons 1 2))
(define ATOMBAD (list 'atom 3 (list 1)))
;; 6종 판정 일치
(emit "DUP-RULE-GOOD" (list (l-rule? GOOD) (bd-rule? GOOD)))
(emit "DUP-RULE-BAD"  (list (l-rule? BAD)  (bd-rule? BAD)))
(emit "DUP-RULE-BAD2" (list (l-rule? BAD2) (bd-rule? BAD2)))
(emit "DUP-LIST-OK"   (list (l-list? (list 1 2)) (bd-list? (list 1 2))))
(emit "DUP-LIST-IMP"  (list (l-list? IMPROPER) (bd-list? IMPROPER)))
(emit "DUP-ATOM-BAD"  (list (l-atom? ATOMBAD) (bd-atom? ATOMBAD)))
;; 크래시 폐쇄
(emit "DUP-ADMIT-BAD" (admit-rule BAD))
(emit "DUP-ALIVE" true)
