;;; langdata.l — dlm 0.0287 언어층 데이터: 11규칙 문법 선언 + 교차 게이트 어휘.
;;;
;;; 이 파일은 코드가 아니라 데이터다. meowdlm_v0.0071 의 fg-decl11 과
;;; causal_ladder/lang_basis 의 인과 어휘를 dlm 트리 안으로 가져와 고정한다.
;;; 원칙: 어휘/표는 게이트가 검증하는 대상이며, 커널 진리와 섞지 않는다.

;; ---------- fg-decl11: meowdlm 0.0070/0.0071 과 동일 선언(무수정 이관) ----------
(define-function fg-decl11 () (list
  (list 'S '=> (list (list 'n '$sn1) (list 'p '$sp1)) (list 'sem 'clause 0 1)
        (list 'Sbj (list 'n '$sn1) (list 'p '$sp1)) (list 'VPred (list 'n '$sn1) (list 'p '$sp1)))
  (list 'Sbj '=> (list (list 'n '$sn1) (list 'p '$sp1 3)) (list 'sem 'np 0 1)
        (list 'DET (list 'n '$dn)) (list 'N (list 'n '$sn1) (list 'guard 'det-n '$dn '$sn1)))
  (list 'Sbj '=> (list (list 'n '$sn1) (list 'p '$sp1) (list 'c '$sc1)) (list 'sem 'np 0)
        (list 'PRON (list 'n '$sn1) (list 'p '$sp1) (list 'c 0)))
  (list 'VPred '=> (list (list 'n '$sn1) (list 'p '$sp1)) (list 'sem 'vp 0)
        (list 'V (list 'v '$v1) (list 'p '$vp1) (list 'n '$vn1)
              (list 'guard 'intr '$v1 '$v1) (list 'guard 'agree '$vp1 '$vn1 '$sp1 '$sn1)))
  (list 'VPred '=> (list (list 'n '$sn1) (list 'p '$sp1)) (list 'sem 'vp 0 1)
        (list 'V (list 'v '$v1) (list 'p '$vp1) (list 'n '$vn1)
              (list 'guard 'tr '$v1 '$v1) (list 'guard 'agree '$vp1 '$vn1 '$sp1 '$sn1))
        (list 'Obj))
  (list 'VPred '=> (list (list 'n '$sn1) (list 'p '$sp1)) (list 'sem 'vp 0 1)
        (list 'COP (list 'p '$vp1) (list 'n '$vn1) (list 'guard 'agree-cop '$vp1 '$vn1 '$sp1 '$sn1))
        (list 'Comp))
  (list 'Obj '=> (list (list 'n '$dn2)) (list 'sem 'np 0 1)
        (list 'DET (list 'n '$dn)) (list 'N (list 'n '$dn2) (list 'guard 'det-n '$dn '$dn2)))
  (list 'Obj '=> () (list 'sem 'np 0) (list 'PRON (list 'c 1)))
  (list 'Comp '=> () (list 'sem 'comp 0) (list 'A)) (list 'Comp '=> () (list 'sem 'comp 0) (list 'PREP)) (list 'Comp '=> () (list 'sem 'comp 0) (list 'Obj))))

;; ---------- 교차 게이트 어휘: 인과 동사/명사 + isa 명사 ----------
;; 6-튜플: (word cat person number case valence). causal_lang.l 과 같은 값.
(set *lf-lex*
  (pn-app (list
    (list "pest" "N" -1 0 -1 "noun") (list "weed" "N" -1 0 -1 "noun")
    (list "flood" "N" -1 0 -1 "noun") (list "crop" "N" -1 0 -1 "noun")
    (list "damage" "N" -1 0 -1 "noun") (list "yield" "N" -1 0 -1 "noun")
    (list "growth" "N" -1 0 -1 "noun") (list "loss" "N" -1 0 -1 "noun")
    (list "mammal" "N" -1 0 -1 "noun") (list "animal" "N" -1 0 -1 "noun")
    (list "living" "N" -1 0 -1 "noun")
    (list "causes" "V" 3 0 -1 "tr") (list "cause" "V" -1 -1 -1 "tr")
    (list "prevents" "V" 3 0 -1 "tr") (list "prevent" "V" -1 -1 -1 "tr")
    (list "increases" "V" 3 0 -1 "tr") (list "increase" "V" -1 -1 -1 "tr")
    (list "decreases" "V" 3 0 -1 "tr") (list "decrease" "V" -1 -1 -1 "tr"))
    *lf-lex*))

;; ---------- 명명 표: 표면 동사 → 커널 술어 (중간 사상 없이 직접) ----------
(set *pn-verb*
  (pn-app (list
    (list "causes" 'pos_edge "tr") (list "cause" 'pos_edge "tr")
    (list "increases" 'pos_edge "tr") (list "increase" 'pos_edge "tr")
    (list "prevents" 'neg_edge "tr") (list "prevent" 'neg_edge "tr")
    (list "decreases" 'neg_edge "tr") (list "decrease" 'neg_edge "tr"))
    *pn-verb*))

;; ---------- 실현 표: 커널 술어 → (3sg bare) ----------
(set *pn-pred*
  (pn-app (list
    (list 'pos_edge "causes" "cause")
    (list 'neg_edge "decreases" "decrease"))
    *pn-pred*))

;; ---------- 셔플 대조: 부호 반전 (과잉 일반화 아님, 술어 사상 사용 여부 검사) ----------
(define *lg-shuf* (list (list 'pos_edge 'neg_edge) (list 'neg_edge 'pos_edge)))
(define-function lg-shuf-of (p)
  (let ((r (pn-assoc1 p *lg-shuf*))) (if (pair? r) (car (cdr r)) p)))