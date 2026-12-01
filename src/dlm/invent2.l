;;; invent2.l — 예외(NAF) 발명 · 보조 술어 발명 · 노이즈 내성 (0.0296).
;;;
;;; 예외 발명: 기본 규칙 r(x,z):-e(x,y),e(y,z) 에 대해
;;;   후보 예외 {없음, not blocked(x), not blocked(y)} 를 생성·채점.
;;;   성층화: 예외 술어(blocked)가 어떤 규칙 머리에도 오면 후보 거부(n-close 'unstratified).
;;; 보조 술어 발명: 3-hop t(x,w) 를 2-body 한도에서 표현하려면
;;;   h(x,z):-e(x,y),e(y,z) + t(x,w):-h(x,z),e(z,w) 가 필요. 비발명 팔은 2-body 로 불가.
;;; 노이즈: 라벨 뒤집힘에서 잘못된 구조 채택 0, 필요 시 기권.
;;;
;;; 선행 조건: logic, infer, neg(NAF), dred(카운터).

(define *i2-edb* ())
(define *i2-blocked* ())
(define *i2-obs* ())
(define *i2-held* ())
(define *i2-obs-t* ())
(define *i2-held-t* ())
(define *i2-obs-n10* ())
(define *i2-obs-n20* ())
(define *i2-obs-n30* ())

;; ---------- 기본 ----------
(define-function i2-facts (atoms i acc)
  (if (not (pair? atoms)) acc
    (i2-facts (cdr atoms) (+ i 1)
      (l-append acc (list (l-fact (concat-strings "e" (number->string i)) (car atoms)))))))
(define-function i2-blocked-facts (ws acc)
  (if (not (pair? ws)) acc
    (i2-blocked-facts (cdr ws)
      (l-append acc (list (l-fact (concat-strings "b" (car ws))
                                  (l-atom 'blocked (list (car ws)))))))))
(define-function i2-base-facts ()
  (l-append (i2-facts *i2-edb* 0 ()) (i2-blocked-facts *i2-blocked* ())))

;; ---------- 규칙 후보 ----------
(define-function i2-rule (head body)
  (l-rule (l-atom (car head) (list (l-var 'x) (l-var 'z)))
          (list (l-atom (car body) (list (l-var 'x) (l-var 'y)))
                (l-atom (cdr body) (list (l-var 'y) (l-var 'z))))))

;; 예외 후보: 0 없음, 1 not blocked(x), 2 not blocked(y)
(define-function i2-rule-exc (base ex)
  (let ((body (l-body base)))
    (cond ((= ex 0) base)
          ((= ex 1) (l-rule (l-head base) (l-append body (list (list 'not (l-atom 'blocked (list (l-var 'x))))))))
          (else (l-rule (l-head base) (l-append body (list (list 'not (l-atom 'blocked (list (l-var 'y)))))))))))

;; ---------- 채점 ----------
(define-function i2-derive (rules)
  (let ((c (n-close (i2-base-facts) rules 200000)))
    (if (equal (l-nth c 0) 'unstratified) () (l-nth c 1))))

(define-function i2-hit? (table atom)
  (if (l-lookup atom table) true false))

(define-function i2-errors (obs table acc)
  (if (not (pair? obs)) acc
    (let* ((row (car obs)) (atom (car row)) (lab (car (cdr row)))
           (got (if (i2-hit? table atom) "yes" "no")))
      (i2-errors (cdr obs) table (+ acc (if (equal got lab) 0 1))))))

(define-function i2-try (rules obs)
  (let ((t (i2-derive rules)))
    (if (not (pair? t)) (list 1000 0)
      (list (i2-errors obs t 0) (l-len t)))))

;; ---------- 예외 탐색 ----------
(define-function i2-exc-search (obs base)
  (let ((e0 (i2-try (list base) obs))
        (e1 (i2-try (list (i2-rule-exc base 1)) obs))
        (e2 (i2-try (list (i2-rule-exc base 2)) obs)))
    (let ((s0 (car e0)) (s1 (car e1)) (s2 (car e2)))
      (cond ((<= s1 s0) (if (<= s1 s2) (list 1 s1) (list 2 s2)))
            ((<= s2 s0) (list 2 s2))
            (else (list 0 s0))))))

;; ---------- 보조 술어 ----------
(define-function i2-aux-rules ()
  (list (l-rule (l-atom 'h (list (l-var 'x) (l-var 'z)))
                (list (l-atom 'e (list (l-var 'x) (l-var 'y)))
                      (l-atom 'e (list (l-var 'y) (l-var 'z)))))
        (l-rule (l-atom 't (list (l-var 'x) (l-var 'w)))
                (list (l-atom 'h (list (l-var 'x) (l-var 'z)))
                      (l-atom 'e (list (l-var 'z) (l-var 'w)))))))
(define-function i2-nonaux-rules ()
  (list (l-rule (l-atom 't (list (l-var 'x) (l-var 'w)))
                (list (l-atom 'e (list (l-var 'x) (l-var 'y)))
                      (l-atom 'e (list (l-var 'y) (l-var 'w)))))))

;; ---------- 실행 보조 ----------
(define-function i2-noise (obs pct base)
  (let ((best (i2-exc-search obs base)))
    (print "NOISE " pct " choice=" (car best) " errors=" (car (cdr best))
           " wrong=" (if (and (= (car best) 0) (> (car (cdr best)) 0)) 1 0) "\n")))

(define-function i2-held-ok (held table)
  (- (l-len held) (i2-errors held table 0)))
