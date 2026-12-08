;;; rt.l — 0415 B: 후보 라벨의 커널 판정 연결(정규화 왕복 + 판정 변화).
;;;
;;; 질문: 언어층이 낸 후보(deep_sem 5형식)를 **정준 l-atom 형태로 정규화**하고 표층으로 되돌린 뒤
;;;       다시 파싱했을 때 동일한 후보가 되는가(왕복), 그리고 그 후보를 커널에 넣으면 **판정 벡터가
;;;       변하는가**(라벨). 라벨이 전부 0 이면 후보 라벨 채널은 이 픽스처에서 불활성이다.
;;;
;;; 판정 벡터(4비트) = (carol-summary, carol-budget, alice-budget, forbid-conflict)
;;;   기준 = 사실만(규칙 0). 후보를 하나씩 더한 뒤 벡터를 다시 계산한다. 라벨 = 벡터 변화.
;;;   쌍 후보도 측정해 **개별 불활성·결합 활성**을 구분한다.
;;;
;;; 정규화: 변수를 등장 순서대로 x,y,z 로 개명하고 원자를 l-atom 으로 재구성.
;;; 실현: 정준형 → 토큰열. 0409 가 지적한 "이해–생성 비대칭(실현 경로 0건)"을 5형식에 대해 닫는다.

;; ---------- 정규화 ----------
(define-function rt-vars (xs acc)
  (if (not (pair? xs)) acc
    (let ((x (car xs)))
      (rt-vars (cdr xs)
        (if (l-var? x)
            (if (l-member? (l-nth x 1) acc) acc (l-append acc (list (l-nth x 1))))
          acc)))))

(define-function rt-name-idx (n names i)
  (if (not (pair? names)) 0
    (if (equal n (car names)) i (rt-name-idx n (cdr names) (+ i 1)))))

(define-function rt-ren (xs names)
  (if (not (pair? xs)) ()
    (cons (if (l-var? (car xs))
              (l-var (l-nth '(x y z w) (rt-name-idx (l-nth (car xs) 1) names 0)))
            (car xs))
          (rt-ren (cdr xs) names))))

(define-function rt-canon-atom (a)
  (l-atom (l-pred a) (rt-ren (l-args a) (rt-vars (l-args a) ()))))

(define-function rt-canon-body (bs)
  (if (not (pair? bs)) () (cons (rt-canon-atom (car bs)) (rt-canon-body (cdr bs)))))

;; 용어 하나 → 정준형 (kind 별로 다른 형태; 참조 해제용)
(define-function rt-canon (tm)
  (cond
    ((or (equal (car tm) 'fact) (equal (car tm) 'state)) (rt-canon-atom (car (cdr tm))))
    ((equal (car tm) 'rule)
     (let ((r (car (cdr tm))))
       (l-rule (rt-canon-atom (l-head r)) (rt-canon-body (l-body r)))))
    ((equal (car tm) 'guard)
     (let ((g (car (cdr tm))))
       (list (rt-canon-atom (car g)) (list 'not (rt-canon-atom (car (cdr (car (cdr g)))))))))
    ((equal (car tm) 'neg) (rt-canon-atom (car (cdr tm))))
    (else ())))

;; ---------- 실현(정준형 → 표층 토큰열) ----------
;; can 원자의 (e can act res) 에서 앞 두 토큰을 버린다
(define-function l-drop2 (xs) (cdr (cdr xs)))
(define-function rt-arg-tok (x) (if (l-var? x) "someone" x))
(define-function rt-toks (xs) (if (not (pair? xs)) () (cons (rt-arg-tok (car xs)) (rt-toks (cdr xs)))))

;; 원자 → 토큰: can(e act res) / blocked(e) 만 표층 어휘를 갖는다.
(define-function rt-atom-toks (a)
  (let ((p (l-pred a)) (as (l-args a)))
    (cond
      ((equal p 'can) (list (rt-arg-tok (l-nth as 0)) "can" (l-nth as 1) (l-nth as 2)))
      ((equal p 'blocked) (list (rt-arg-tok (l-nth as 0)) "is" "blocked"))
      (else ()))))

(define-function rt-surface (kind c)
  (cond
    ((or (equal kind 'fact) (equal kind 'state)) (rt-atom-toks c))
    ((equal kind 'rule)
     (l-append (list "if") (l-append (rt-atom-toks (l-nth (l-body c) 0))
               (l-append (list "then") (rt-atom-toks (l-head c))))))
    ((equal kind 'guard)
     (l-append (rt-atom-toks (car c))
       (l-append (list "unless") (rt-atom-toks (car (cdr (car (cdr c))))))))
    ((equal kind 'neg)                       ; no one can <act> <res>  (can 원자의 첫 인자=변수는 생략)
     (l-append (list "no" "one" "can") (l-drop2 (rt-atom-toks c))))
    (else ())))

;; ---------- 커널 판정 벡터 ----------
(define-function rt-has (table p args)
  (if (l-lookup (l-atom p args) table) 1 0))

(define-function rt-vec (table negs)
  (list (rt-has table 'can (list "carol" "read" "summary"))
        (rt-has table 'can (list "carol" "read" "budget"))
        (rt-has table 'can (list "alice" "read" "budget"))
        (l-len (n-conflicts table negs ()))))

(define-function rt-vec-eq (a b)
  (if (not (pair? a)) 1 (if (equal (car a) (car b)) (rt-vec-eq (cdr a) (cdr b)) 0)))

(define-function rt-verdict (facts rules negs)
  (rt-vec (l-nth (n-close facts rules 8000) 1) negs))

(define-function rt-show (tag v lab)
  (print tag " vec=" (l-nth v 0) (l-nth v 1) (l-nth v 2) (l-nth v 3) " label=" lab "\n"))

;; ---------- 주 실행 ----------
(define-function rt-row (terms base i facts negs)
  (if (not (pair? terms)) 0
    (let* ((tm (car terms))
           (kind (car tm))
           (c (rt-canon tm))
           (sf (rt-surface kind c))
           (back (if (pair? sf) (ds-term sf) ()))
           (rt (if (and (pair? back) (equal (car back) kind)
                        (equal (rt-canon back) c)) 1 0))
           (adopt (if (equal kind 'abstain) 0 1))
           (rules (if (equal kind 'rule) (list c) ()))
           (negs2 (if (equal kind 'neg) (list (list 'not c)) negs))
           (v (rt-verdict facts rules negs2))
           (lab (if (= 1 (rt-vec-eq v base)) 0 1)))
      (print "RT " i "|" kind "|adopt=" adopt "|rt=" rt
             "|vec=" (l-nth v 0) (l-nth v 1) (l-nth v 2) (l-nth v 3)
             "|label=" lab "\n")
      (rt-row (cdr terms) base (+ i 1) facts negs))))

(define-function rt-pairs (facts raw negs base)
  (let* ((r5 (l-nth raw 0)) (r6 (l-nth raw 1))
         (v1 (rt-verdict facts (list r5 r6) negs))
         (w (l-rule (l-atom 'can (list (l-var 'x) "write" "report"))
                    (list (l-atom 'can (list (l-var 'x) "read" "budget")))))
         (v2 (rt-verdict facts (l-append raw (list w)) negs)))
    (rt-show "RTPAIR r5+r6" v1 (if (= 1 (rt-vec-eq v1 base)) 0 1))
    (rt-show "RTPAIR r5+r6+write-rule" v2 (if (= 1 (rt-vec-eq v2 base)) 0 1))))

(define-function rt-main ()
  (let* ((terms *ds-terms*)
         (facts (ds-facts terms ()))
         (raw (ds-rules terms ()))
         (guards (l-filter (lambda (tm) (equal (car tm) 'guard)) terms))
         (rules (ds-apply-guards raw guards ()))
         (negs (ds-negs terms ()))
         (base (rt-verdict facts () ())))
    (print "RT-BASE vec=" (l-nth base 0) (l-nth base 1) (l-nth base 2) (l-nth base 3) "\n")
    (rt-row terms base 0 facts negs)
    (rt-pairs facts raw negs base)
    (let ((full (rt-verdict facts rules negs)))
      (rt-show "RT-FULL" full (if (= 1 (rt-vec-eq full base)) 0 1)))
    (print "RT-DONE\n")
    (print "RT-END\n")))

(rt-main)
