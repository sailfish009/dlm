;;; auto: tools/xrev_oracle.py — 관측/정답/후보만. 참 규칙은 여기 없다.
(define *xr-facts* (list
  (l-fact "f1" (l-atom 'pos_edge (list "pest" "damage")))
  (l-fact "f2" (l-atom 'pos_edge (list "weed" "damage")))
  (l-fact "f3" (l-atom 'pos_edge (list "damage" "loss")))
  (l-fact "f4" (l-atom 'neg_edge (list "damage" "yield")))
  (l-fact "f5" (l-atom 'neg_edge (list "flood" "yield")))
  (l-fact "f6" (l-atom 'neg_edge (list "flood" "damage")))
  (l-fact "f7" (l-atom 'neg_edge (list "weed" "loss")))
))

;; 후보 규칙 풀 (참 2 + 거짓 2). 선택은 커널 증명·부정 보존으로만 한다.
(define *xr-cand-rules* (list
  (l-rule (l-atom 'pos_edge (list (l-var 'x) (l-var 'z)))
          (list (l-atom 'pos_edge (list (l-var 'x) (l-var 'y)))
                (l-atom 'pos_edge (list (l-var 'y) (l-var 'z)))))
  (l-rule (l-atom 'neg_edge (list (l-var 'x) (l-var 'z)))
          (list (l-atom 'pos_edge (list (l-var 'x) (l-var 'y)))
                (l-atom 'neg_edge (list (l-var 'y) (l-var 'z)))))
  (l-rule (l-atom 'neg_edge (list (l-var 'x) (l-var 'z)))
          (list (l-atom 'neg_edge (list (l-var 'x) (l-var 'y)))
                (l-atom 'pos_edge (list (l-var 'y) (l-var 'z)))))
  (l-rule (l-atom 'pos_edge (list (l-var 'x) (l-var 'z)))
          (list (l-atom 'neg_edge (list (l-var 'x) (l-var 'y)))
                (l-atom 'neg_edge (list (l-var 'y) (l-var 'z))))))

(define *xr-obs* (list
  (list 0 ("flood" "harms" "yield") "yes")
  (list 1 ("pest" "causes" "loss") "yes")
  (list 2 ("pest" "boosts" "damage") "yes")
  (list 3 ("pest" "decreases" "loss") "yes")
  (list 4 ("weed" "decreases" "yield") "yes")
  (list 5 ("pests" "decrease" "yield") "yes")
  (list 6 ("weed" "causes" "loss") "yes")
  (list 7 ("flood" "harms" "damage") "yes")
))
(define *xr-held* (list
  (list 0 ("pest" "causes" "damage") "yes")
  (list 1 ("pest" "causes" "loss") "yes")
  (list 2 ("flood" "decreases" "yield") "yes")
  (list 3 ("pest" "decreases" "yield") "yes")
  (list 4 ("pest" "decreases" "loss") "yes")
  (list 5 ("loss" "causes" "pest") "no")
  (list 6 ("flood" "harms" "yield") "yes")
  (list 7 ("pest" "boosts" "damage") "yes")
  (list 8 ("weed" "causes" "loss") "yes")
  (list 9 ("weed" "decreases" "yield") "yes")
))
;; 개정 후에도 도출되면 안 되는 음성 원자(과잉 일반화 감시)
(define *xr-neg* (list (l-atom 'neg_edge (list "pest" "loss")) (l-atom 'pos_edge (list "pest" "yield")) (l-atom 'neg_edge (list "weed" "growth")) (l-atom 'pos_edge (list "flood" "loss"))))

;; 단어 후보: (word cats lf pred p3 bare normpair)
(define *xr-word-cands* (list
  (list "harms"
    (list (list "harms" (list "V") (list "harms" "V" 3 0 -1 "tr") 'neg_edge () () ())
          (list "harms" (list "V") (list "harms" "V" 3 0 -1 "tr") 'pos_edge () () ())))
  (list "boosts"
    (list (list "boosts" (list "V") (list "boosts" "V" 3 0 -1 "tr") 'pos_edge () () ())
          (list "boosts" (list "V") (list "boosts" "V" 3 0 -1 "tr") 'neg_edge () () ())))
  (list "pests"
    (list (list "pests" (list "A" "N") (list "pests" "N" -1 1 -1 "noun") () () () (list "pests" "pest"))
          (list "pests" (list "V") (list "pests" "V" -1 0 -1 "tr") 'neg_edge () () ()))))

(define *xr-pool* (list
  (list 0 ("flood" "harms" "yield") "yes")
  (list 1 ("pest" "causes" "loss") "yes")
  (list 2 ("pest" "boosts" "damage") "yes")
  (list 3 ("pest" "decreases" "loss") "yes")
  (list 4 ("weed" "decreases" "yield") "yes")
  (list 5 ("pests" "decrease" "yield") "yes")
  (list 6 ("weed" "causes" "loss") "yes")
  (list 7 ("flood" "harms" "damage") "yes")
))
(define *xr-qpool* (list
  (list 0 ("pest" "causes" "damage"))
  (list 1 ("pest" "causes" "loss"))
  (list 2 ("flood" "decreases" "yield"))
  (list 3 ("pest" "decreases" "yield"))
  (list 4 ("pest" "decreases" "loss"))
  (list 5 ("loss" "causes" "pest"))
  (list 6 ("flood" "harms" "yield"))
  (list 7 ("pest" "boosts" "damage"))
  (list 8 ("weed" "causes" "loss"))
  (list 9 ("weed" "decreases" "yield"))
))

