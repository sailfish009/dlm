;;; dred.l — 증분 폐쇄(델타 추가 + EDB 재도출 삭제).
;;;
;;; 설계(사전등록):
;;;   EDB 원자 집합(*dr-edb*)과 규칙(*dr-rules*)이 진실 원천. *dr-facts* 는 현재 폐쇄 표.
;;;   추가: 새 사실에서 출발하는 델타 전파(세미-나이브). 몸체 위치별 조인만 한다.
;;;   삭제: EDB 에서 재도출(전체 폐쇄). 결과는 동일하며, 비용 이득은 없다(정직한 경계).
;;;   불변식: 어떤 편집 뒤에도 dr-facts 원자 집합 = l-close(현재 EDB, 현재 규칙).
;;; 비용: l-solve 의 *steps* 누적(*dr-work*). 전체 재계산도 같은 척도.
;;;
;;; 선행 조건: logic, infer.

(define *dr-edb* ())
(define *dr-facts* ())
(define *dr-rules* ())
(define *dr-next* 0)
(define *dr-work* 0)
(define *dr-budget* 200000)
(define *dr-log* ())

;; ---------- 기본 ----------
(define-function dr-id (prefix n) (concat-strings prefix (number->string n)))
(define-function dr-in? (a table) (if (l-lookup a table) true false))
(define-function dr-rule-of (rid r) (list rid r))
(define-function dr-rid (x) (car x))
(define-function dr-rule (x) (car (cdr x)))

(define-function dr-edb-facts (edb i acc)
  (if (not (pair? edb)) acc
    (dr-edb-facts (cdr edb) (+ i 1) (l-append acc (list (l-fact (dr-id "e" i) (car edb)))))))

(define-function dr-full (edb rules)
  (set *steps* 0) (set *exhausted* false) (set *budget* *dr-budget*)
  (l-nth (l-close (dr-edb-facts edb 0 ()) (l-map dr-rule rules) *dr-budget*) 1))

(define-function dr-full-cost ()
  (set *steps* 0) (set *exhausted* false) (set *budget* *dr-budget*)
  (l-close (dr-edb-facts *dr-edb* 0 ()) (l-map dr-rule *dr-rules*) *dr-budget*)
  *steps*)

(define-function dr-new-id ()
  (set *dr-next* (+ *dr-next* 1)) (dr-id "i" *dr-next*))

(define-function dr-solve (body table sub)
  (set *steps* 0) (set *exhausted* false) (set *budget* *dr-budget*)
  (let ((r (l-solve body table sub)))
    (set *dr-work* (+ *dr-work* *steps*)) r))

(define-function dr-rest-body (body pos i acc)
  (if (not (pair? body)) acc
    (if (= i pos) (dr-rest-body (cdr body) pos (+ i 1) acc)
      (dr-rest-body (cdr body) pos (+ i 1) (l-append acc (list (car body)))))))

(define-function dr-add-heads (r table new subs i)
  (if (>= i (l-len subs)) (list table new)
    (let* ((sub (l-nth subs i)) (h (l-subst-atom (l-head r) sub)))
      (if (and (l-ground-atom? h) (not (dr-in? h table)))
        (let ((f (l-fact (dr-new-id) h)))
          (dr-add-heads r (l-append table (list f)) (l-append new (list f)) subs (+ i 1)))
        (dr-add-heads r table new subs (+ i 1))))))

(define-function dr-prop-pos (r table delta new pos i)
  (if (>= i (l-len delta)) (list table new)
    (let* ((d (l-fact-atom (l-nth delta i)))
           (s0 (l-unify-atom (l-nth (l-body r) pos) d (l-subst ()))))
      (if (not s0) (dr-prop-pos r table delta new pos (+ i 1))
        (let* ((rest (dr-rest-body (l-body r) pos 0 ()))
               (subs (dr-solve rest table s0))
               (tn (dr-add-heads r table new subs 0)))
          (dr-prop-pos r (car tn) delta (car (cdr tn)) pos (+ i 1)))))))

(define-function dr-prop-rule (r table delta new pos)
  (if (>= pos (l-len (l-body r))) (list table new)
    (let ((res (dr-prop-pos r table delta new pos 0)))
      (dr-prop-rule r (car res) delta (car (cdr res)) (+ pos 1)))))

(define-function dr-prop (rules table delta new)
  (if (not (pair? rules)) (list table new)
    (let ((res (dr-prop-rule (dr-rule (car rules)) table delta new 0)))
      (dr-prop (cdr rules) (car res) delta (car (cdr res))))))

(define-function dr-saturate (rules table delta acc)
  (if (not (pair? delta)) (list table acc)
    (let ((res (dr-prop rules table delta ())))
      (dr-saturate rules (car res) (car (cdr res)) (l-append acc (car (cdr res)))))))

;; ---------- 편집 API ----------
(define-function dr-seed (edb rules closure)
  (set *dr-edb* edb) (set *dr-rules* rules) (set *dr-facts* closure)
  (set *dr-next* 0) (set *dr-work* 0) 0)

(define-function dr-reset (edb rules)
  (set *dr-edb* edb) (set *dr-rules* rules) (set *dr-next* 0) (set *dr-work* 0)
  (set *dr-facts* (dr-full edb rules)) 0)

(define-function dr-add-fact (atom)
  (if (dr-in? atom *dr-facts*) 0
    (let* ((f (l-fact (dr-new-id) atom)) (table (l-append *dr-facts* (list f))))
      (set *dr-edb* (l-append *dr-edb* (list atom)))
      (set *dr-facts* (car (dr-saturate *dr-rules* table (list f) ()))) 0)))

(define-function dr-add-rule (rid r)
  (set *dr-rules* (l-append *dr-rules* (list (dr-rule-of rid r))))
  (set *dr-facts* (car (dr-saturate *dr-rules* *dr-facts* *dr-facts* ()))) 0)

(define-function dr-rederive ()
  (set *steps* 0) (set *exhausted* false) (set *budget* *dr-budget*)
  (set *dr-facts* (dr-full *dr-edb* *dr-rules*))
  (set *dr-work* (+ *dr-work* *steps*)) 0)

(define-function dr-del-fact (atom)
  (set *dr-edb* (l-filter (lambda (a) (not (equal a atom))) *dr-edb*))
  (dr-rederive) 0)

(define-function dr-del-rule (rid)
  (set *dr-rules* (l-filter (lambda (x) (not (equal rid (dr-rid x)))) *dr-rules*))
  (dr-rederive) 0)

;; ---------- 비교 ----------
(define-function dr-atom-set1 (table acc)
  (let ((cur table) (out acc))
    (while (pair? cur) (set out (cons (l-fact-atom (car cur)) out)) (set cur (cdr cur)))
    out))
(define-function dr-atom-set (table) (dr-atom-set1 table ()))
(define-function dr-same? (a b)
  (and (= (l-len a) (l-len b)) (not (l-any? (lambda (x) (not (l-member? x b))) a))))
(define-function dr-full-atoms () (dr-full *dr-edb* *dr-rules*))