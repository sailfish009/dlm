;;; cyclicsearch_v0.0001 - explicit bounded/resumable search state.
;;; State: (sr status budget queue answers failures)
;;; status: "running" | "suspended" | "exhausted"
;;; queue item: (candidate assumptions)
;;; answers/failures are data; branch assumptions travel per item.

(define-function sr-nth (xs n)
  (let ((cur xs) (i n))
    (while (and (pair? cur) (> i 0)) (set cur (cdr cur)) (set i (- i 1)))
    (if (pair? cur) (car cur) ())))

(define-function sr-len (xs)
  (let ((n 0) (cur xs))
    (while (pair? cur) (set n (+ n 1)) (set cur (cdr cur)))
    n))

(define-function sr-state (status budget queue answers failures)
  (list 'sr status budget queue answers failures))
(define-function sr-status (st) (sr-nth st 1))
(define-function sr-budget (st) (sr-nth st 2))
(define-function sr-queue (st) (sr-nth st 3))
(define-function sr-answers (st) (sr-nth st 4))
(define-function sr-failures (st) (sr-nth st 5))

(define-function sr-start (queue budget)
  (let ((status (cond ((not (pair? queue)) "exhausted")
                      ((<= budget 0) "suspended")
                      (else "running"))))
    (sr-state status budget queue () ())))

(define-function sr-after-step-status (rest newbudget)
  (cond ((not (pair? rest)) "exhausted")
        ((<= newbudget 0) "suspended")
        (else "running")))

(define-function sr-step (st)
  (let* ((status (sr-status st)) (budget (sr-budget st))
         (queue (sr-queue st)) (answers (sr-answers st)) (failures (sr-failures st)))
    (cond
      ((not (equal status "running")) st)
      ((not (pair? queue)) (sr-state "exhausted" budget () answers failures))
      ((<= budget 0) (sr-state "suspended" budget queue answers failures))
      (else
       (let* ((item (car queue)) (rest (cdr queue)) (nb (- budget 1))
              (newans (nd-append answers (list item)))
              (ns (sr-after-step-status rest nb)))
         (sr-state ns nb rest newans failures))))))

(define-function sr-step-check (st gate)
  (let* ((status (sr-status st)) (budget (sr-budget st))
         (queue (sr-queue st)) (answers (sr-answers st)) (failures (sr-failures st)))
    (cond
      ((not (equal status "running")) st)
      ((not (pair? queue)) (sr-state "exhausted" budget () answers failures))
      ((<= budget 0) (sr-state "suspended" budget queue answers failures))
      (else
       (let* ((item (car queue)) (rest (cdr queue)) (nb (- budget 1))
              (name (sr-nth item 0)) (graph (sr-nth item 1)) (assump (sr-nth item 2))
              (r (gate graph)) (ok (equal (car r) "valid"))
              (ns (sr-after-step-status rest nb)))
         (if ok
             (sr-state ns nb rest
               (nd-append answers (list (list 'ok name graph assump))) failures)
           (sr-state ns nb rest answers
             (nd-append failures (list (list 'invalid name (car (cdr r)) assump))))))))))

(define-function sr-run (st)
  (let ((cur st))
    (while (equal (sr-status cur) "running")
      (set cur (sr-step cur)))
    cur))

(define-function sr-run-check (st gate)
  (let ((cur st))
    (while (equal (sr-status cur) "running")
      (set cur (sr-step-check cur gate)))
    cur))

(define-function sr-resume (st extra)
  (let ((nb (+ (sr-budget st) extra)))
    (let ((ns (if (and (= nb 0) (equal (sr-status st) "suspended")) "suspended" (sr-status st))))
      (if (and (equal (sr-status st) "suspended") (> nb 0) (pair? (sr-queue st)))
          (set ns "running") ())
      (sr-state ns nb (sr-queue st) (sr-answers st) (sr-failures st)))))
