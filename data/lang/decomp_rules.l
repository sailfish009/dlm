;;; decomp_rules.l — dlm 0.0504: 언어 분해 규칙 라이브러리 (데이터).
;;; 레코드: (kind tpl sem pattern)
;;;   kind    결과 종류: fact | state | rule | guard | neg
;;;   tpl     템플릿 id (deep_sem 의 tpl 과 동일: fact/state/if-then/unless/noone)
;;;   sem     payload 빌더 태그
;;;   pattern 항목 리스트:
;;;     "tok"                  리터럴 토큰
;;;     (slot NAME KIND)       슬롯 1토큰, KIND 는 *dr-vocab* 종류
;;;     (cat clause)           절 하나 (fact/state) — 재귀
;;;     (split "lit" LHS RHS)  리터럴로 좌우를 나눠 각각 패턴 매칭
(define *dr-vocab*
  (list
    (list 'user  (list "alice" "bob" "carol" "someone"))
    (list 'act   (list "read" "write"))
    (list 'res   (list "report" "summary" "budget" "archive"))
    (list 'state (list "blocked"))))

(define *dr-rules*
  (list
    ;; if <clause> then <clause>
    (list 'rule 'if-then 'rule
          (list (list 'split "then"
                      (list "if" (list 'cat 'clause))
                      (list (list 'cat 'clause)))))
    ;; <clause> unless <clause>
    (list 'guard 'unless 'guard
          (list (list 'split "unless"
                      (list (list 'cat 'clause))
                      (list (list 'cat 'clause)))))
    ;; no one can <act> <res>
    (list 'neg 'noone 'neg
          (list "no" "one" "can" (list 'slot 'a 'act) (list 'slot 'r 'res)))
    ;; <ent> can <act> <res>
    (list 'fact 'fact 'fact
          (list (list 'slot 'e 'user) "can" (list 'slot 'a 'act) (list 'slot 'r 'res)))
    ;; <ent> is <state>
    (list 'state 'state 'state
          (list (list 'slot 'e 'user) "is" (list 'slot 's 'state)))))
