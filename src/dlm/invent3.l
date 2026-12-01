;;; invent3.l — 후보 평가: 인덱스 기반 단일규칙 검사(폐쇄 없이) (0.0299).
;;;
;;; 후보 (q r exc) 는 p0(x,z) :- q(x,y), r(y,z) [+ not blocked(x|z)].
;;; 인덱스: (pred . firstarg) → facts. 관측 (p0,a,b) 마다 q(a,y)·r(y,b) 존재를 버킷으로 확인.
;;; exc=1: blocked(a) 이면 거짓, exc=2: blocked(b) 이면 거짓.
;;; 정확성: 같은 후보를 ix-close 로 평가한 결과와 표본 대조(게이트).

(define *i3-facts* ())
(define *i3-obs* ())
(define *i3-cands* ())
(define *i3-true* ())
(define *i3-idx* ())
(define *i3-blocked* ())
(define *i3-evals* 0)
(define *i3-work* 0)

(define-function i3-facts-l (atoms i acc)
  (if (not (pair? atoms)) acc
    (i3-facts-l (cdr atoms) (+ i 1)
      (l-append acc (list (l-fact (concat-strings "f" (number->string i)) (car atoms)))))))

;; ---------- 인덱스 ----------
(define-function i3-put (idx p a f)
  (let ((out ()) (cur idx) (done 0))
    (while (pair? cur)
      (let ((e (car cur)))
        (if (and (= done 0) (equal p (car e)) (equal a (car (cdr e))))
          (begin (set out (cons (list p a (cons f (car (cdr (cdr e))))) out)) (set done 1))
          (set out (cons e out))))
      (set cur (cdr cur)))
    (if (= done 1) out (cons (list p a (list f)) out))))

(define-function i3-build (facts idx)
  (if (not (pair? facts)) idx
    (let ((a (car facts)))
      (i3-build (cdr facts) (i3-put idx (l-pred a) (l-nth (l-args a) 0) a)))))

(define-function i3-bucket (idx p a)
  (let ((cur idx) (out ()))
    (while (and (pair? cur) (not (pair? out)))
      (let ((e (car cur)))
        (if (and (equal p (car e)) (equal a (car (cdr e)))) (set out (car (cdr (cdr e)))))
      )
      (set cur (cdr cur)))
    out))

(define-function i3-has (idx p a b)
  (let ((cur (i3-bucket idx p a)) (hit false))
    (while (and (pair? cur) (not hit))
      (set *i3-work* (+ *i3-work* 1))
      (if (equal b (l-nth (l-args (car cur)) 1)) (set hit true))
      (set cur (cdr cur)))
    hit))

;; ---------- 후보 검사 ----------
(define-function i3-blocked? (w)
  (let ((cur *i3-blocked*) (hit false))
    (while (and (pair? cur) (not hit)) (if (equal w (car cur)) (set hit true)) (set cur (cdr cur)))
    hit))

(define-function i3-holds (c a b)
  (let ((q (car c)) (r (car (cdr c))) (exc (car (cdr (cdr c)))))
    (if (and (= exc 1) (i3-blocked? a)) false
      (if (and (= exc 2) (i3-blocked? b)) false
        (let ((cur (i3-bucket *i3-idx* q a)) (hit false))
          (while (and (pair? cur) (not hit))
            (if (i3-has *i3-idx* r (l-nth (l-args (car cur)) 1) b) (set hit true))
            (set cur (cdr cur)))
          hit)))))

(define-function i3-errs (c obs acc)
  (if (not (pair? obs)) acc
    (let* ((row (car obs)) (a (car row)) (lab (car (cdr row)))
           (args (l-args a))
           (got (if (i3-holds c (l-nth args 0) (l-nth args 1)) "yes" "no")))
      (i3-errs c (cdr obs) (+ acc (if (equal got lab) 0 1))))))

(define-function i3-eval (c)
  (set *i3-evals* (+ *i3-evals* 1))
  (i3-errs c *i3-obs* 0))

;; ---------- 선택(while, 지연 없음) ----------
(define-function i3-best ()
  (let ((i 0) (n (l-len *i3-cands*)) (best ()) (be 999))
    (while (< i n)
      (let* ((c (l-nth *i3-cands* i)) (e (i3-eval c)))
        (if (< e be) (begin (set best (list c e)) (set be e))))
      (set i (+ i 1)))
    best))
