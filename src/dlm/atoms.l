(define *atoms* ())
(define *atom-next* 0)
(defdata ATOM (atom id type datum values))
(define-function at-seq (a) (match-data ATOM a ((atom id typ datum vals) (list id typ datum vals)))) (define-function at-id (a) (vl-nth (at-seq a) 0))
(define-function at-type (a) (vl-nth (at-seq a) 1)) (define-function at-datum (a) (vl-nth (at-seq a) 2))
(define-function at-values (a) (vl-nth (at-seq a) 3))
(define-function at-val-str (v)
  (cond
    ((string? v) v)
    ((pair? v) (concat-strings "(" (u-join (map at-val-str v) " ") ")"))
    ((equal v ()) "()")
    (else (number->string v))))
(define-function at-values-str (vals)
  (if (not (pair? vals)) ""
    (u-join (map [concat-strings (car _) "=" (at-val-str (cadr _))] vals) ";")))
(define-function at-add (typ datum vals)
  (let* ((hit (some [and (equal (at-type _) typ) (equal (at-datum _) datum)] *atoms*)))
    (if hit
        (let* ((id (at-id hit)))
          (set *atoms*
            (map (lambda (a)
                   (if (equal (at-id a) id) (list 'atom id typ datum vals) a))
                 *atoms*))
          id)
      (let* ((id (concat-strings "a" (number->string *atom-next*))))
        (set *atom-next* (+ *atom-next* 1))
        (push *atoms* (list 'atom id typ datum vals))
        id))))
(define-function at-value-get (vals key)
  (let* ((hit (some [equal (car _) key] vals)))
    (if hit (cadr hit) "")))
(define-function at-var? (x)
  (and (string? x) (> (string-length x) 0) (= (string-at x 0) 63)))
(define-function at-match-list (pats vals envs)
  (cond
    ((not (pair? pats)) (if (pair? vals) () envs))
    ((not (pair? vals)) ())
    (else
     (let* ((out ()))
       (each e envs
         (each e2 (at-match-term (car pats) (car vals) e)
           (push out e2)))
       (at-match-list (cdr pats) (cdr vals) (list-reverse out))))))
(define-function at-match-term (pat val env)
  (cond
    ((at-var? pat)
     (let* ((hit (some [equal (car _) pat] env)))
       (if hit (if (equal (cadr hit) val) (list env) ())
         (list (vl-append env (list (list pat val)))))))
    ((string? pat) (if (and (string? val) (equal pat val)) (list env) ()))
    ((pair? pat) (if (pair? val) (at-match-list pat val (list env)) ()))
    ((and (equal pat ()) (equal val ())) (list env))
    (else ())))
(define-function at-search (pat env)
  (cond
    ((and (pair? pat) (equal (car pat) "Choice"))
     (let* ((out ()))
       (each p (cdr pat)
         (each r (at-search p env) (push out r)))
       (list-reverse out)))
    ((and (pair? pat) (equal (car pat) "And"))
     (let* ((res (list (list env ()))))
       (each p (cdr pat)
         (let* ((nr ()))
           (each cur res
             (each m (at-search p (car cur))
               (push nr (list (car m) (vl-append (cadr cur) (cadr m))))))
           (set res (list-reverse nr))))
       res))
    ((and (pair? pat) (equal (car pat) "Absent"))
     (if (not (pair? (cdr pat))) ()
       (let* ((ms (at-search (cadr pat) env)))
         (if (pair? ms) () (list (list env ()))))))
    ((and (pair? pat) (equal (car pat) "Quote"))
     (if (not (pair? (cdr pat))) ()
       (let* ((lit (cadr pat)) (out ()))
         (each a *atoms*
           (when (equal (at-datum a) lit)
             (push out (list env (list (at-datum a))))))
         (list-reverse out))))
    (else
     (let* ((out ()))
       (each a *atoms*
         (let* ((envs (at-match-term pat (at-datum a) env)))
           (each e envs (push out (list e (list (at-datum a)))))))
       (list-reverse out)))))
(define-function at-join-bindings (env)
  (if (not (pair? env)) "none"
    (u-join (map [concat-strings (car _) "=" (at-val-str (cadr _))] env) ",")))
(define-function at-join-atoms (atoms)
  (u-join (map at-val-str atoms) ";"))
(define-function at-serialize (res)
  (if (not (pair? res)) "none"
    (u-join (map [concat-strings "bind(" (at-join-bindings (car _)) ");atoms("
                   (at-join-atoms (cadr _)) ")"] res) "~")))
(define-function at-query (pat)
  (let* ((res (at-search pat ())))
    (list 'aquery (concat-strings (number->string (list-length res)) "|"
      (at-serialize res)))))
(define-function at-parse (toks)
  (let* ((stack (list ())) (done false))
    (each t toks
      (unless done
        (cond
          ((equal t "(") (set stack (cons () stack)))
          ((equal t ")")
           (if (cdr stack)
               (let* ((top (car stack))
                      (parent (car (cdr stack)))
                      (newparent (cons (list-reverse top) parent)))
                 (set stack (cons newparent (cdr (cdr stack)))))
             (set done true)))
          (else (set stack (cons (cons t (car stack)) (cdr stack)))))))
    (let* ((forms (if (pair? stack) (list-reverse (car stack)) ())))
      (if (pair? forms) (car forms) ()))))
(define-function at-parse-one (toks)
  (let* ((f (at-parse toks))) (if f (list f ()) ())))
(define-function at-load-theory ()
  (set *atoms* ()) (set *atom-next* 0)
  (let* ((nf 0) (nr 0) (nd 0))
    (each f *del-facts*
      (let* ((fid (concat-strings "fact_" (u-norm f))))
        (at-add "Fact" (list "Fact" fid f) (list (list "status" "active")))
        (set nf (+ nf 1))))
    (each r *del-strict*
      (at-add "Strict" (list "Strict" (vl-nth r 0) (vl-nth r 1)
                             (u-join (vl-nth r 2) ";"))
        (list (list "status" "active")))
      (set nr (+ nr 1)))
    (each r *del-def*
      (at-add "DefRule" (list "DefRule" (vl-nth r 0) (vl-nth r 1)
                              (u-join (vl-nth r 2) ";")
                              (let* ((u (vl-nth r 3))) (if (pair? u) (u-join u ";") "-")))
        (list (list "status" "active")))
      (set nd (+ nd 1)))
    (list 'atomsload (concat-strings (number->string nf) "|"
      (number->string nr) "|" (number->string nd) "|"
      (number->string (list-length *atoms*))))))
(define-function at-sync ()
  (set *atoms* (keep [not (u-in? (at-type _) '("Fact" "Strict" "DefRule"))] *atoms*))
  (let* ((frame (if (> (string-length *frame-cur*) 0) *frame-cur* "base")))
    (each f *del-facts*
      (let* ((fid (concat-strings "fact_" (u-norm f))))
        (at-add "Fact" (list "Fact" fid f)
          (list (list "status" "active") (list "frame" frame)))))
    (each atom *del-retracted*
      (at-add "Retracted" (list "Retracted" atom)
        (list (list "status" "retracted") (list "frame" frame))))
    (list 'atomsync (concat-strings frame "|"
      (number->string (list-length *del-facts*)) "|"
      (number->string (list-length *del-retracted*)) "|"
      (number->string (list-length *atoms*))))))
(define-function at-addquery (name pat)
  (at-add "Query" (list "Query" name) (list (list "pattern" pat) (list "status" "query")))
  (list 'aaddquery (concat-strings name "|" (number->string (list-length *atoms*)))))
(define-function at-query-pattern (a)
  (let* ((hit (some [equal (car _) "pattern"] (at-values a))))
    (if hit (cadr hit) ())))
(define-function at-term-has? (term val)
  (cond
    ((string? term) (equal term val))
    ((pair? term) (some [at-term-has? _ val] term))
    (else false)))
(define-function at-res-has? (res val)
  (some (lambda (r)
          (or (some [at-term-has? (cadr _) val] (car r))
              (some [at-term-has? _ val] (cadr r)))) res))
(define-function at-reverse (val)
  (let* ((out ()))
    (each a *atoms*
      (when (equal (at-type a) "Query")
        (let* ((pat (at-query-pattern a))
               (res (at-search pat ())))
          (when (at-res-has? res val)
            (push out (vl-nth (at-datum a) 1))))))
    (list 'areverse (concat-strings val "|" (number->string (list-length out)) "|"
      (if (pair? out) (u-join (list-reverse out) ",") "none")))))
(define-function at-values-cmd (key pat)
  (let* ((vals ()))
    (each a *atoms*
      (when (pair? (at-match-term pat (at-datum a) ()))
        (let* ((v (at-value-get (at-values a) key)))
          (push vals (if (equal v "") "none" (at-val-str v))))))
    (set vals (list-reverse vals))
    (list 'avalues (concat-strings key "|" (number->string (list-length vals)) "|"
      (if (pair? vals) (u-join vals ";") "none")))))
(define-function at-status ()
  (let* ((cnt (lambda (t) (list-length (keep [equal (at-type _) t] *atoms*)))))
    (list 'astatus (concat-strings (number->string (list-length *atoms*)) "|"
      (number->string ((lambda () (list-length (keep [equal (at-type _) "Fact"] *atoms*))))) "|"
      (number->string (list-length (keep [equal (at-type _) "Strict"] *atoms*))) "|"
      (number->string (list-length (keep [equal (at-type _) "DefRule"] *atoms*))) "|"
      (number->string (list-length (keep [equal (at-type _) "Query"] *atoms*)))))))
(define-function at-assert (form)
  (if (not (and form (string? (car form))))
      (list 'aassert "fail|syntax")
    (begin
      (at-add (car form) form (list (list "status" "asserted")))
      (list 'aassert (concat-strings (car form) "|" (number->string (list-length *atoms*)))))))
(define-function at-reset ()
  (set *atoms* ()) (set *atom-next* 0)
  (list 'areset 'ok))
