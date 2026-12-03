;;; dred 픽스처 — EDB 원자 6 + 규칙 3. 편집 스크립트는 start.l 에 고정.
(define *dr-base-edb* (list
  (l-atom 'pos_edge (list "pest" "damage"))
  (l-atom 'pos_edge (list "damage" "loss"))
  (l-atom 'neg_edge (list "damage" "yield"))
  (l-atom 'isa (list "cat" "mammal"))
  (l-atom 'isa (list "mammal" "animal"))))
(define *dr-base-rules* (list
  (list "r1" (l-rule (l-atom 'pos_edge (list (l-var 'x) (l-var 'z)))
                     (list (l-atom 'pos_edge (list (l-var 'x) (l-var 'y)))
                           (l-atom 'pos_edge (list (l-var 'y) (l-var 'z))))))
  (list "r2" (l-rule (l-atom 'neg_edge (list (l-var 'x) (l-var 'z)))
                     (list (l-atom 'pos_edge (list (l-var 'x) (l-var 'y)))
                           (l-atom 'neg_edge (list (l-var 'y) (l-var 'z))))))
  (list "r3" (l-rule (l-atom 'isa (list (l-var 'x) (l-var 'z)))
                     (list (l-atom 'isa (list (l-var 'x) (l-var 'y)))
                           (l-atom 'isa (list (l-var 'y) (l-var 'z))))))))
