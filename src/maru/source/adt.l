;;; adt.l — dlm 0.0512: 합 타입 선언 + 전개 시점 완전성 검사 매칭.
;;; Coalton 급 타입체커 없이 define-form 만으로: defdata / match-data.
;;; 값 표현은 기존 태그 리스트 그대로: (ctor arg1 ...) 또는 0항은 (ctor).

(define *adt-types* ())
(define adt-n 0)
(define-function adt-fresh () (set adt-n (+ adt-n 1)) (string->symbol (concat-strings "adt-v" (number->string adt-n))))
(define-function adt-ctor-name (c) (if (pair? c) (car c) c))
(define-function adt-decl (name)
  (let ((hit (l-assoc name *adt-types*))) (if (pair? hit) (car (cdr hit)) ())))
(define-function adt-names (ctors acc)
  (if (not (pair? ctors)) acc
      (adt-names (cdr ctors) (l-append acc (list (adt-ctor-name (car ctors)))))))
(define-function adt-pat-ctor (p) (if (pair? p) (car p) p))
(define-function adt-covered (clauses acc)
  (if (not (pair? clauses)) acc
      (adt-covered (cdr clauses) (l-append acc (list (adt-pat-ctor (car (car clauses))))))))
(define-function adt-missing (ctors covered out)
  (if (not (pair? ctors)) out
      (adt-missing (cdr ctors) covered
        (if (l-member? (car ctors) covered) out (l-append out (list (car ctors)))))))
(define-function adt-drop (e n) (if (= n 0) e `(cdr ,(adt-drop e (- n 1)))))
(define-function adt-arg (v k) `(car ,(adt-drop v k)))
(define-function adt-binds (v vars k acc)
  (if (not (pair? vars)) acc
      (adt-binds v (cdr vars) (+ k 1) (l-append acc (list (list (car vars) (adt-arg v k)))))))
(define-function adt-cond-code (clauses v)
  (if (not (pair? clauses)) `(error "match-data: no matching constructor")
      (let* ((cl (car clauses)) (pat (car cl)) (body (cdr cl)))
        (if (equal pat '_)
            `(let () ,@body)
            (let* ((ctor (adt-pat-ctor pat)) (vars (if (pair? pat) (cdr pat) ()))
                   (binds (adt-binds v vars 1 ())))
              `(if (equal (car ,v) ',ctor)
                   (let ,binds (let () ,@body))
                   ,(adt-cond-code (cdr clauses) v)))))))

(define-form defdata (name . ctors)
  (set *adt-types* (l-append *adt-types* (list (list name ctors))))
  `(quote ,name))

(define-form match-data (tname expr . clauses)
  (let* ((decl (adt-decl tname))
         (ctors (adt-names (if (pair? decl) decl ()) ()))
         (covered (adt-covered clauses ()))
         (wild (l-member? '_ covered))
         (missing (if wild () (adt-missing ctors covered ()))))
    (if (not (pair? decl))
        (error (concat-strings "match-data: unknown type " (symbol->string tname)))
        (if (pair? missing)
            (error (concat-strings "match-data: non-exhaustive " (symbol->string tname)
                                   " missing " (symbol->string (car missing))))
            (let ((v (adt-fresh)))
              `(let ((,v ,expr)) ,(adt-cond-code clauses v)))))))
