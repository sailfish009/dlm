;;; auto: tools/two_oracle.py
(define *tw-arm* 0)
(define *tw-facts* (list (l-atom 'p1 (list "a" "b")) (l-atom 'p1 (list "b" "c")) (l-atom 'p1 (list "c" "d")) (l-atom 'p1 (list "d" "e")) (l-atom 'p2 (list "b" "u")) (l-atom 'p2 (list "c" "v")) (l-atom 'p2 (list "d" "w")) (l-atom 'p2 (list "e" "x")) (l-atom 'p3 (list "a" "c")) (l-atom 'p3 (list "b" "d")) (l-atom 'p4 (list "c" "y")) (l-atom 'p4 (list "d" "y"))))
(define *tw-obs* (list
  (list (l-atom 'p0 (list "b" "v")) "yes")
  (list (l-atom 'p0 (list "a" "y")) "no")
  (list (l-atom 'p0 (list "b" "y")) "no")
  (list (l-atom 'p0 (list "c" "w")) "yes")
  (list (l-atom 'p0 (list "d" "x")) "yes")
  (list (l-atom 'p0 (list "a" "u")) "yes")
))
(define *tw-cands* (list (list 'p0 'p0) (list 'p0 'p1) (list 'p0 'p2) (list 'p0 'p3) (list 'p0 'p4) (list 'p0 'p5) (list 'p0 'p6) (list 'p0 'p7) (list 'p0 'p8) (list 'p0 'p9) (list 'p1 'p0) (list 'p1 'p1) (list 'p1 'p2) (list 'p1 'p3) (list 'p1 'p4) (list 'p1 'p5) (list 'p1 'p6) (list 'p1 'p7) (list 'p1 'p8) (list 'p1 'p9) (list 'p2 'p0) (list 'p2 'p1) (list 'p2 'p2) (list 'p2 'p3) (list 'p2 'p4) (list 'p2 'p5) (list 'p2 'p6) (list 'p2 'p7) (list 'p2 'p8) (list 'p2 'p9) (list 'p3 'p0) (list 'p3 'p1) (list 'p3 'p2) (list 'p3 'p3) (list 'p3 'p4) (list 'p3 'p5) (list 'p3 'p6) (list 'p3 'p7) (list 'p3 'p8) (list 'p3 'p9) (list 'p4 'p0) (list 'p4 'p1) (list 'p4 'p2) (list 'p4 'p3) (list 'p4 'p4) (list 'p4 'p5) (list 'p4 'p6) (list 'p4 'p7) (list 'p4 'p8) (list 'p4 'p9) (list 'p5 'p0) (list 'p5 'p1) (list 'p5 'p2) (list 'p5 'p3) (list 'p5 'p4) (list 'p5 'p5) (list 'p5 'p6) (list 'p5 'p7) (list 'p5 'p8) (list 'p5 'p9) (list 'p6 'p0) (list 'p6 'p1) (list 'p6 'p2) (list 'p6 'p3) (list 'p6 'p4) (list 'p6 'p5) (list 'p6 'p6) (list 'p6 'p7) (list 'p6 'p8) (list 'p6 'p9) (list 'p7 'p0) (list 'p7 'p1) (list 'p7 'p2) (list 'p7 'p3) (list 'p7 'p4) (list 'p7 'p5) (list 'p7 'p6) (list 'p7 'p7) (list 'p7 'p8) (list 'p7 'p9) (list 'p8 'p0) (list 'p8 'p1) (list 'p8 'p2) (list 'p8 'p3) (list 'p8 'p4) (list 'p8 'p5) (list 'p8 'p6) (list 'p8 'p7) (list 'p8 'p8) (list 'p8 'p9) (list 'p9 'p0) (list 'p9 'p1) (list 'p9 'p2) (list 'p9 'p3) (list 'p9 'p4) (list 'p9 'p5) (list 'p9 'p6) (list 'p9 'p7) (list 'p9 'p8) (list 'p9 'p9)))
(define *tw-true* (list 'p1 'p2))
(define *tw-wrong* (list 'p3 'p4))

