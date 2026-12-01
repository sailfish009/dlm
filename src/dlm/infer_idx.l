;;; infer_idx.l — 인덱스 조인 폐쇄(0.0294). l-close 와 원자 집합이 동일해야 한다.
;;;
;;; 인덱스: (pred bucket-alist). bucket = (key facts), key = 첫 인자의 접지 값.
;;;   첫 인자가 접지/바인딩이면 해당 버킷만, 미바인딩 변수면 pred 전체 버킷을 쓴다.
;;; 라운드마다 표에서 인덱스를 재구축한다(라운드 수 ≈ 깊이).
;;; 계측: *n-unify*(시도), *n-cand*(후보 수), *n-look*(중복검사), *n-bucket*(키 조회).
;;;
;;; 선행 조건: logic, infer(카운터/예산).

(define *ix-n-cand* 0)
(define *ix-n-bucket* 0)

;; ---------- 인덱스 구축(모두 while 기반) ----------
(define-function ix-key (args sub)
  (if (not (pair? args)) 'any
    (let ((a (l-walk (car args) sub)))
      (if (l-constant? a) a 'any))))

(define-function ix-bucket-get (buckets key)
  (let ((cur buckets) (out ()))
    (while (and (pair? cur) (not (pair? out)))
      (if (equal key (car (car cur))) (set out (car cur)))
      (set cur (cdr cur)))
    out))

(define-function ix-bucket-put (buckets key f)
  (let ((out ()) (cur buckets) (done 0))
    (while (pair? cur)
      (if (and (= done 0) (equal key (car (car cur))))
        (begin (set out (cons (list key (cons f (car (cdr (car cur))))) out)) (set done 1))
        (set out (cons (car cur) out)))
      (set cur (cdr cur)))
    (if (= done 1) out (cons (list key (list f)) out))))

(define-function ix-pred-put (idx pred f)
  (let ((out ()) (cur idx) (done 0) (key (ix-key (l-args (l-fact-atom f)) (l-subst ()))))
    (while (pair? cur)
      (if (and (= done 0) (equal pred (car (car cur))))
        (begin (set out (cons (list pred (ix-bucket-put (car (cdr (car cur))) key f)) out)) (set done 1))
        (set out (cons (car cur) out)))
      (set cur (cdr cur)))
    (if (= done 1) out (cons (list pred (list (list key (list f)))) out))))

(define-function ix-index (facts)
  (let ((idx ()) (cur facts))
    (while (pair? cur)
      (let ((a (l-fact-atom (car cur))))
        (set idx (ix-pred-put idx (l-pred a) (car cur))))
      (set cur (cdr cur)))
    idx))

;; ---------- 조회(while 기반) ----------
(define-function ix-pred-buckets (idx pred)
  (let ((cur idx) (out ()))
    (while (and (pair? cur) (not (pair? out)))
      (if (equal pred (car (car cur))) (set out (car (cdr (car cur)))))
      (set cur (cdr cur)))
    out))

(define-function ix-bucket-facts (buckets key)
  (let ((hit (ix-bucket-get buckets key)))
    (if (pair? hit) (car (cdr hit)) ())))

(define-function ix-all-facts (buckets)
  (let ((out ()) (cur buckets))
    (while (pair? cur)
      (set out (l-append out (car (cdr (car cur)))))
      (set cur (cdr cur)))
    out))

(define-function ix-cands (idx atom sub)
  (let ((pred (l-pred atom)) (key (ix-key (l-args atom) sub)))
    (set *ix-n-bucket* (+ *ix-n-bucket* 1))
    (if (equal key 'any) (ix-all-facts (ix-pred-buckets idx pred))
      (ix-bucket-facts (ix-pred-buckets idx pred) key))))

;; ---------- 해 ----------
(define-function ix-solve (body idx sub)
  (if (not body)
    (list sub)
    (if (not (l-spend))
      ()
      (let ((out ()))
        (list-do f (ix-cands idx (car body) sub)
          (set *n-unify* (+ *n-unify* 1))
          (set *ix-n-cand* (+ *ix-n-cand* 1))
          (let ((s2 (l-unify-atom (car body) (l-fact-atom f) sub)))
            (if s2 (set out (l-append out (ix-solve (cdr body) idx s2))))))
        out))))

;; ---------- 도출/폐쇄 ----------
;; 표 중복검사를 버킷으로: (pred, 첫 인자) 버킷 안에서만 비교한다.
(define-function ix-table-in? (atom idx)
  (let* ((pred (l-pred atom))
         (args (l-args atom))
         (key (if (pair? args) (car args) 'any))
         (facts (if (equal key 'any) (ix-all-facts (ix-pred-buckets idx pred))
                  (ix-bucket-facts (ix-pred-buckets idx pred) key))))
    (l-any? (lambda (f) (equal (l-atom-key atom) (l-atom-key (l-fact-atom f)))) facts)))

(define-function ix-derive (table idx rules next-id)
  (let ((new ()) (id next-id) (n 0))
    (list-do r rules
      (if (not *exhausted*)
        (list-do sub (ix-solve (l-body r) idx (l-subst ()))
          (let ((head (l-subst-atom (l-head r) sub)))
            (if (and (l-ground-atom? head)
                     (not (ix-table-in? head idx))
                     (not (l-fact-in? (l-atom-key head) new)))
              (begin
                (set *n-append* (+ *n-append* (l-len new)))
                (set new (l-append new (list (l-fact (concat-strings "d" (number->string id)) head))))
                (set id (+ id 1)))))))
      (set n (+ n 1)))
    (list new id)))

(define-function ix-close (facts rules budget)
  (set *steps* 0) (set *exhausted* false) (set *budget* budget)
  (set *ix-n-cand* 0) (set *ix-n-bucket* 0)
  (let ((table facts) (id 0) (changed true))
    (while (and changed (not *exhausted*))
      (let* ((idx (ix-index table)) (r (ix-derive table idx rules id)) (new (car r)))
        (set id (l-nth r 1))
        (if new
          (begin (set *n-append* (+ *n-append* (l-len table)))
                 (set table (l-append table new)))
          (set changed false))))
    (list (if *exhausted* 'unknown 'complete) table *steps*)))
