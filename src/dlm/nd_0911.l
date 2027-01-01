;;; cyclicsearch_v0.0001 - minimal Screamer-style nondeterministic core.
;;; Computations: (lambda (success failure) result).
;;; success: (lambda (value next-failure) result)
;;; failure: (lambda () result)
;;; No host call/cc; no Common Lisp/Screamer runtime dependency.

(define-function nd-append (a b)
  (if (not (pair? a)) b
    (cons (car a) (nd-append (cdr a) b))))

(define-function nd-return (x)
  (lambda (sk fk) (sk x fk)))

(define-function nd-fail ()
  (lambda (sk fk) (fk)))

(define-function nd-lazy (thunk)
  (lambda (sk fk) ((thunk) sk fk)))

(define-function nd-either (a b)
  (lambda (sk fk) (a sk (lambda () (b sk fk)))))

(define-function nd-bind (m f)
  (lambda (sk fk)
    (m (lambda (x nfk) ((f x) sk nfk)) fk)))

(define-function nd-choices (xs)
  (if (not (pair? xs)) (nd-fail)
    (nd-either (nd-return (car xs))
               (nd-lazy (lambda () (nd-choices (cdr xs)))))))

(define-function nd-monad-map (m f)
  (nd-bind m (lambda (x) (nd-return (f x)))))

(define-function nd-one (m)
  (m (lambda (x nfk) (list 'ok x))
     (lambda () (list 'fail))))

(define-function nd-all (m)
  (let ((out ()))
    (m (lambda (x nfk)
         (set out (nd-append out (list x)))
         (nfk))
       (lambda () 'done))
    out))
