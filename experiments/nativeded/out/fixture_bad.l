;; 자동 생성 (ded.c --emit-maru). 수정 금지.
(define ded-n 16)
(define ded-edges (list (list 0 1) (list 0 3) (list 1 2) (list 2 3) (list 2 7) (list 3 4) (list 4 5) (list 5 6) (list 6 7) (list 7 8) (list 7 9) (list 8 9) (list 9 10) (list 10 11) (list 11 12) (list 12 13) (list 13 14) (list 14 15)))
(define ded-blocked (list 5 11))
(define q0 (list 0 3 2 1 (list 0 1 4)))
(define q1 (list 0 15 20 0 (list)))
(define q2 (list 4 8 20 0 (list)))
