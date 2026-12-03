;;; lex_causal.l — 33규칙 문법(sem.l)이 인과 어휘를 파싱하도록 *lexicon* 범주만 확장한다.
;;;
;;; 주의: 이 파일은 sem458 회귀 게이트(B1)에 넣지 않는다(458 코퍼스 수치 고정).
;;; 교차 개정 실험(xrev)에서만 로드한다. 6-튜플(*lf-lex*)과 명명 표는 langdata.l 담당.
;;; 선행 조건: pname.l(pn-app), logic.l(l-nth) 로드 후.
(set *lexicon*
  (pn-app (list
    (list "pest" (list "A" "N")) (list "weed" (list "A" "N"))
    (list "flood" (list "A" "N")) (list "crop" (list "A" "N"))
    (list "damage" (list "A" "N")) (list "yield" (list "A" "N"))
    (list "growth" (list "A" "N")) (list "loss" (list "A" "N"))
    (list "causes" (list "V")) (list "cause" (list "V"))
    (list "decreases" (list "V")) (list "decrease" (list "V"))
    (list "increases" (list "V")) (list "increase" (list "V")))
    *lexicon*))

;; 초기 상태에는 "pests"(복수), "harms", "boosts" 가 없다 → 언어 결함의 원천.
;; 언어 1-편집은 아래 두 부품을 함께 켠다(어휘 범주 + 동치 정규화).
(define-function xr-lex-add-on ()
  (set *lexicon* (cons (list "pests" (list "A" "N")) *lexicon*)))

(define-function xr-norm-add-on ()
  (set *pn-norm* (cons (list "pests" "pest") *pn-norm*))
  (set *pn-norm-on* 1))