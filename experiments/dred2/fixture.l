;;; diamond: a→b, a→c, b→d, c→d, d→e (transitivity)
(define *d2-edb* (list
  (l-atom 'reach (list "a" "b")) (l-atom 'reach (list "a" "c"))
  (l-atom 'reach (list "b" "d")) (l-atom 'reach (list "c" "d"))
  (l-atom 'reach (list "d" "e"))))
(define *d2-rules* (list
  (list "r1" (l-rule (l-atom 'reach (list (l-var 'x) (l-var 'z)))
                     (list (l-atom 'reach (list (l-var 'x) (l-var 'y)))
                           (l-atom 'reach (list (l-var 'y) (l-var 'z))))))))
