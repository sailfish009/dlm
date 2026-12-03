;;; deep_sem.l — 통제 영어 조각 → 커널 구조(사실·규칙·예외·3항·금지) + 증명서.
;;;
;;; 기존 sem.l(33규칙)은 조건절/예외/3항을 표현하지 못한다. 여기서는 **템플릿 문법**으로
;;; 그 부분만 닫고, 각 템플릿은 (tpl-id, 소비 토큰 수, 인식 여부) 증명서를 남긴다.
;;; 템플릿이 맞지 않으면 빈 리스트(기권)다. 추측 파싱 없음.
;;;
;;; 템플릿(정확한 토큰열):
;;;   fact  : <ent> can <act> <res>            → (atom can (ent act res))         [3항]
;;;   state : <ent> is blocked                 → (atom blocked (ent))              [1항]
;;;   rule  : if <clause> then <clause>        → (rule head body)
;;;   guard : <clause> unless <state>          → (guard pred (not exc))
;;;   neg   : no one can <act> <res>           → 금지 스키마(사용자 전개)
;;;
;;; 선행 조건: logic.l, infer.l(예산), neg.l, pname.l(*pn-verb*), langdata.l.

;; ---------- 어휘(데이터) ----------
(define *ds-terms* ())
(define *ds-users* (list "alice" "bob" "carol"))
(define *ds-acts* (list "read" "write"))
(define *ds-res* (list "report" "summary" "budget" "archive"))
(define *ds-states* (list "blocked"))

;; ---------- 유틸 ----------
(define-function ds-len (xs) (l-len xs))
(define-function ds-split-at (xs i acc)
  (if (not (pair? xs)) (list acc ())
    (if (= i 0) (list acc xs)
      (ds-split-at (cdr xs) (- i 1) (l-append acc (list (car xs)))))))
(define-function ds-find (w xs i)
  (if (not (pair? xs)) -1 (if (equal w (car xs)) i (ds-find w (cdr xs) (+ i 1)))))
(define-function ds-take (xs n) (car (ds-split-at xs n ())))
(define-function ds-drop (xs n) (car (cdr (ds-split-at xs n ()))))
(define-function ds-var (w) (if (equal w "someone") (l-var 'x) w))

;; 상태 술어는 표면어가 아니라 커널 심볼이다(문자열 술어는 l-atom? 을 통과하지 못한다).
(define-function ds-state-pred (w) (if (equal w "blocked") 'blocked 'unknown))

;; ---------- 절(clause) 인식 ----------
;; 반환: (atom tpl-id) 또는 ()
(define-function ds-clause (toks)
  (cond
    ((and (= (ds-len toks) 3) (equal (l-nth toks 1) "is")
          (l-member? (l-nth toks 2) *ds-states*)
          (l-member? (l-nth toks 0) (l-append *ds-users* (list "someone"))))
     (list (l-atom (ds-state-pred (l-nth toks 2)) (list (ds-var (l-nth toks 0)))) 'state))
    ((and (= (ds-len toks) 4) (equal (l-nth toks 1) "can")
          (l-member? (l-nth toks 0) (l-append *ds-users* (list "someone")))
          (l-member? (l-nth toks 2) *ds-acts*)
          (l-member? (l-nth toks 3) *ds-res*))
     (list (l-atom 'can (list (ds-var (l-nth toks 0)) (l-nth toks 2) (l-nth toks 3))) 'fact))
    (else ())))

;; ---------- 문장 → 용어(term) ----------
;; 반환: (kind payload tpl consumed ok)
(define-function ds-term (toks)
  (let ((n (ds-len toks)) (ti (ds-find "then" toks 0)) (ui (ds-find "unless" toks 0)))
    (cond
      ((and (> ti 0) (equal (car toks) "if") (> n (+ ti 1)))
       (let* ((b (ds-clause (ds-take (cdr toks) (- ti 1))))
              (h (ds-clause (ds-drop toks (+ ti 1)))))
         (if (and (pair? b) (pair? h))
           (list 'rule (l-rule (car h) (list (car b))) 'if-then n true)
           (list 'abstain () 'if-then 0 false))))
      ((and (> ui 0) (< ui (- n 1)))
       (let* ((h (ds-clause (ds-take toks ui)))
              (e (ds-clause (ds-drop toks (+ ui 1)))))
         (if (and (pair? h) (pair? e))
           (list 'guard (list (car h) (list 'not (car e))) 'unless n true)
           (list 'abstain () 'unless 0 false))))
      ((and (>= n 5) (equal (car toks) "no") (equal (l-nth toks 1) "one"))
       (let ((c (ds-clause (l-append (list "someone") (ds-drop toks 2)))))
         (if (pair? c)
           (list 'neg (car c) 'noone n true)
           (list 'abstain () 'noone 0 false))))
      (else
       (let ((c (ds-clause toks)))
         (if (pair? c)
           (list (car (cdr c)) (car c) (car (cdr c)) n true)
           (list 'abstain () 'none 0 false)))))))

;; ---------- 용어 → 커널 ----------
(define-function ds-facts (terms acc)
  (if (not (pair? terms)) acc
    (let ((tm (car terms)))
      (ds-facts (cdr terms)
        (if (or (equal (car tm) 'fact) (equal (car tm) 'state))
            (l-append acc (list (l-fact (concat-strings "d" (number->string (l-len acc))) (car (cdr tm)))))
          acc)))))
(define-function ds-rules (terms acc)
  (if (not (pair? terms)) acc
    (ds-rules (cdr terms) (if (equal (car (car terms)) 'rule) (l-append acc (list (car (cdr (car terms))))) acc))))

;; guard: 머리 술어가 같은 규칙들의 몸체 끝에 (not exc) 를 붙인다.
(define-function ds-guard-of (head guards)
  (if (not (pair? guards)) ()
    (let ((g (car (cdr (car guards)))))
      (if (equal (l-atom-key head) (l-atom-key (car g))) (car (cdr g)) (ds-guard-of head (cdr guards))))))
(define-function ds-apply-guards (rules guards acc)
  (if (not (pair? rules)) acc
    (let* ((r (car rules)) (g (ds-guard-of (l-head r) guards)))
      (ds-apply-guards (cdr rules) guards
        (l-append acc (list (l-rule (l-head r)
          (if (pair? g) (l-append (l-body r) (list g)) (l-body r)))))))))

(define-function ds-expand-neg (schema us)
  (if (not (pair? us)) ()
    (cons (list 'not (l-atom (l-pred schema)
                             (cons (car us) (cdr (l-args schema)))))
          (ds-expand-neg schema (cdr us)))))


;; 금지: 사용자 전개(스키마 → ground neg)
(define-function ds-negs (terms acc)
  (if (not (pair? terms)) acc
    (let ((tm (car terms)))
      (ds-negs (cdr terms)
        (if (equal (car tm) 'neg)
          (l-append acc (ds-expand-neg (car (cdr tm)) *ds-users*))
          acc)))))
;; ---------- 게이트 본체 ----------
(define-function ds-show-terms (terms i)
  (if (not (pair? terms)) 0
    (begin
      (print "TERM " i "|" (car (car terms)) "|" (car (cdr (car terms))) "|"
             (car (cdr (cdr (car terms)))) "|" (car (cdr (cdr (cdr (car terms))))) "\n")
      (ds-show-terms (cdr terms) (+ i 1)))))

(define-function ds-count (table pred act res n)
  (if (not (pair? table)) n
    (let ((a (l-fact-atom (car table))))
      (ds-count (cdr table) pred act res
        (if (and (equal pred (l-pred a)) (equal act (l-nth (l-args a) 1))
                 (equal res (l-nth (l-args a) 2))) (+ n 1) n)))))
(define-function ds-has? (table a) (if (l-lookup a table) 1 0))

(define-function ds-main ()
  (let* ((terms *ds-terms*)
         (facts (ds-facts terms ()))
         (raw (ds-rules terms ()))
         (guards (l-filter (lambda (tm) (equal (car tm) 'guard)) terms))
         (rules (ds-apply-guards raw guards ()))
         (negs (ds-negs terms ())))
    (ds-show-terms terms 0)
    (print "ASSEMBLE facts=" (l-len facts) " raw-rules=" (l-len raw) " guards=" (l-len guards)
           " rules=" (l-len rules) " negs=" (l-len negs) "\n")
    (let ((c (n-close facts rules 8000)))
      (print "CLOSE status=" (l-nth c 0) " new=" (- (l-len (l-nth c 1)) (l-len facts))
             " summary=" (ds-count (l-nth c 1) 'can "read" "summary" 0)
             " budget=" (ds-count (l-nth c 1) 'can "read" "budget" 0) "\n")
      (print "GOALS carol-budget=" (ds-has? (l-nth c 1) (l-atom 'can (list "carol" "read" "budget")))
             " alice-budget=" (ds-has? (l-nth c 1) (l-atom 'can (list "alice" "read" "budget")))
             " bob-budget=" (ds-has? (l-nth c 1) (l-atom 'can (list "bob" "read" "budget"))) "\n")
      (print "CONFLICT n=" (l-len (n-conflicts (l-nth c 1) negs ())) "\n")
      ;; 예외 제거 대조: guard 를 빼면 budget 이 3명 모두 도출되어야 한다.
      (let* ((raw2 (ds-apply-guards raw () ()))
             (c2 (n-close facts raw2 8000)))
        (print "EXC-OFF budget=" (ds-has? (l-nth c2 1) (l-atom 'can (list "alice" "read" "budget")))
               (ds-has? (l-nth c2 1) (l-atom 'can (list "bob" "read" "budget")))
               (ds-has? (l-nth c2 1) (l-atom 'can (list "carol" "read" "budget"))) "\n"))
      ;; 계층화 위반: blocked 를 머리로 하는 규칙 → unstratified
      (let ((bad (l-append rules (list (l-rule (l-atom 'blocked (list (l-var 'x)))
                                             (list (l-atom 'can (list (l-var 'x) "read" "report"))))))))
        (print "UNSTRAT status=" (l-nth (n-close facts bad 4000) 0) "\n"))
      ;; 금지 충돌: budget 에서 write 를 도출하는 규칙은 금지 원자와 충돌해야 한다.
      (let* ((cand (l-rule (l-atom 'can (list (l-var 'x) "write" "report"))
                           (list (l-atom 'can (list (l-var 'x) "read" "budget")))))
             (c3 (n-close facts (l-append rules (list cand)) 8000)))
        (print "FORBID n=" (l-len (n-conflicts (l-nth c3 1) negs ())) "\n"))))
  (print "END\n"))