;;; neg.l — 계층화 부정(negation as failure) 폐쇄 + 예외 규칙.
;;;
;;; 규칙 몸체의 리터럴은 원자 또는 (not atom) 이다. (not a) 는 현재 테이블에서
;;; a 의 해가 없을 때 참(NAF). 비단조이므로 **계층화 조건**을 강제한다:
;;;   부정 리터럴의 술어는 어떤 규칙의 머리에도 등장하면 안 된다(그 술어는 EDB).
;;; 위반하면 폐쇄는 'unstratified 를 돌려주고 아무 것도 도출하지 않는다.
;;;
;;; 증명은 양의 Horn p-prove 를 그대로 쓴다(부정 리터럴은 폐쇄 단계에서 소거되므로,
;;; 증명 트리는 양의 부분만 담는다). 이는 0.0289 게이트의 계약이다.

(define-function n-lit? (x)
  (or (l-atom? x)
      (and (l-shape? x 2) (equal (car x) 'not) (l-atom? (l-nth x 1)))))
(define-function n-neg? (x) (and (l-shape? x 2) (equal (car x) 'not)))
(define-function n-inner (x) (l-nth x 1))

(define-function n-rule? (r)
  (and (l-shape? r 3) (equal (car r) 'rule)
       (l-atom? (l-nth r 1)) (l-list? (l-nth r 2))
       (not (l-any? (lambda (x) (not (n-lit? x))) (l-nth r 2)))))

;; ---------- 계층화 검사 ----------
(define-function n-head-preds (rules acc)
  (if (not (pair? rules)) acc
    (n-head-preds (cdr rules) (l-append acc (list (l-pred (l-head (car rules))))))))
(define-function n-lit-preds (body acc)
  (if (not (pair? body)) acc
    (n-lit-preds (cdr body)
      (if (n-neg? (car body)) (l-append acc (list (l-pred (n-inner (car body))))) acc))))
(define-function n-neg-preds (rules acc)
  (if (not (pair? rules)) acc
    (n-neg-preds (cdr rules) (n-lit-preds (l-body (car rules)) acc))))
(define-function n-any-member? (xs ys)
  (if (not (pair? xs)) false
    (if (l-member? (car xs) ys) true (n-any-member? (cdr xs) ys))))
(define-function n-stratified? (rules)
  (not (n-any-member? (n-head-preds rules ()) (n-neg-preds rules ()))))

;; ---------- NAF 해 ----------
;; 몸체 리터럴을 왼쪽부터: 양의 원자는 사실과 단일화, (not a) 는 a 의 해가 없을 때만 통과.
(define-function n-solve1 (body facts sub)
  (if (not body) (list sub)
    (if (not (l-spend)) ()
      (if (n-neg? (car body))
        (let ((g (l-subst-atom (n-inner (car body)) sub)))
          (if (and (l-ground-atom? g) (not (l-lookup g facts)))
            (n-solve1 (cdr body) facts sub) ()))
        (let ((out ()))
          (list-do f facts
            (let ((s2 (l-unify-atom (car body) (l-fact-atom f) sub)))
              (if s2 (set out (l-append out (n-solve1 (cdr body) facts s2))))))
          out)))))

(define-function n-derive (table rules next-id)
  (let ((new ()) (id next-id) (i 0))
    (list-do r rules
      (if (not *exhausted*)
        (list-do sub (n-solve1 (l-body r) table (l-subst ()))
          (let ((head (l-subst-atom (l-head r) sub)))
            (if (and (l-ground-atom? head)
                     (not (l-fact-in? (l-atom-key head) table))
                     (not (l-fact-in? (l-atom-key head) new)))
              (begin
                (set new (l-append new (list (l-fact (concat-strings "n" (number->string id)) head))))
                (set id (+ id 1)))))))
      (set i (+ i 1)))
    (list new id)))

(define-function n-close (facts rules budget)
  (if (not (n-stratified? rules))
    (list 'unstratified facts 0)
    (begin
      (set *steps* 0) (set *exhausted* false) (set *budget* budget)
      (let ((table facts) (id 0) (changed true))
        (while (and changed (not *exhausted*))
          (let* ((r (n-derive table rules id)) (new (car r)))
            (set id (l-nth r 1))
            (if new (set table (l-append table new)) (set changed false))))
        (list (if *exhausted* 'unknown 'complete) table *steps*)))))

;; ---------- 금지(음성) 원자 충돌 ----------
;; declared: (list (not (atom pred args)) ...) — 도출되면 충돌.
(define-function n-conflicts (table negs acc)
  (if (not (pair? negs)) acc
    (let ((g (n-inner (car negs))))
      (n-conflicts table (cdr negs)
        (if (l-lookup g table) (l-append acc (list g)) acc)))))