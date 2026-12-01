;;; two.l — 2층 분업(0.0298): 제안기(싼 통계 점수) vs 커널 검증.
;;;
;;; 후보: p0(x,z) :- q(x,y), r(y,z)
;;; 제안 점수: 양성 매치 - 2×음성 매치 (커널 없이 셈)
;;; 커널: 후보 규칙으로 폐쇄 → 관측 오류(음성 보존 포함)
;;; Arm A: 전 후보 커널.  Arm B: 상위 k만 커널.  Arm C: 1위 채택(검증 없음).
;;; 오염: 오답 후보를 1위로 올림 — 커널은 거부해야 한다.

(define *tw-facts* ())
(define *tw-obs* ())
(define *tw-cands* ())
(define *tw-true* ())
(define *tw-wrong* ())

(define-function tw-facts-l ()
  (let ((out ()) (i 0) (cur *tw-facts*))
    (while (pair? cur)
      (set out (cons (l-fact (concat-strings "f" (number->string i)) (car cur)) out))
      (set i (+ i 1))
      (set cur (cdr cur)))
    out))

(define-function tw-rule (c)
  (l-rule (l-atom 'p0 (list (l-var 'x) (l-var 'z)))
          (list (l-atom (car c) (list (l-var 'x) (l-var 'y)))
                (l-atom (car (cdr c)) (list (l-var 'y) (l-var 'z))))))

(define-function tw-has (p a b cur)
  (if (not (pair? cur)) false
    (let ((f (car cur)))
      (if (and (equal p (l-pred f)) (equal a (l-nth (l-args f) 0))
               (equal b (l-nth (l-args f) 1)))
        true
        (tw-has p a b (cdr cur))))))

(define-function tw-match-c (q r x z cur)
  (if (not (pair? cur)) false
    (let ((f (car cur)))
      (if (and (equal q (l-pred f)) (equal x (l-nth (l-args f) 0)))
        (if (tw-has r (l-nth (l-args f) 1) z *tw-facts*) true
          (tw-match-c q r x z (cdr cur)))
        (tw-match-c q r x z (cdr cur))))))

(define-function tw-match (c x z)
  (tw-match-c (car c) (car (cdr c)) x z *tw-facts*))

(define-function tw-score (c obs)
  (if (not (pair? obs)) 0
    (let* ((row (car obs)) (a (car row)) (lab (car (cdr row)))
           (x (l-nth (l-args a) 0)) (z (l-nth (l-args a) 1)))
      (+ (if (tw-match c x z) (if (equal lab "yes") 1 -2) 0)
         (tw-score c (cdr obs))))))

(define-function tw-errs (c obs tbl)
  (if (not (pair? obs)) 0
    (let* ((row (car obs)) (a (car row)) (lab (car (cdr row)))
           (got (if (l-lookup a tbl) "yes" "no")))
      (+ (if (equal got lab) 0 1)
         (tw-errs c (cdr obs) tbl)))))

(define-function tw-eval (c)
  (tw-errs c *tw-obs* (l-nth (l-close (tw-facts-l) (list (tw-rule c)) 200000) 1)))

(define-function tw-ins (x xs)
  (if (not (pair? xs)) (list x)
    (if (>= (car x) (car (car xs))) (cons x xs) (cons (car xs) (tw-ins x (cdr xs))))))

(define-function tw-sort (xs)
  (if (not (pair? xs)) () (tw-ins (car xs) (tw-sort (cdr xs)))))

(define-function tw-rank ()
  (let ((out ()) (cur *tw-cands*))
    (while (pair? cur)
      (set out (cons (list (tw-score (car cur) *tw-obs*) (car cur)) out))
      (set cur (cdr cur)))
    (tw-sort out)))

(define-function tw-topk (ranked k acc)
  (if (or (not (pair? ranked)) (<= k 0)) acc
    (tw-topk (cdr ranked) (- k 1) (l-append acc (list (car ranked))))))

(define-function tw-best (ranked acc)
  (if (not (pair? ranked)) acc
    (let* ((c (car (cdr (car ranked)))) (e (tw-eval c))
           (prev (if (pair? acc) (car (cdr acc)) 999)))
      (tw-best (cdr ranked) (if (< e prev) (list c e) acc)))))

(define-function tw-contam (ranked)
  (l-append (list (list 1000 (list 'p3 'p4))) ranked))
