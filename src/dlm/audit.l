;;; audit.l — dlm 0.0485: 증명 의존성 감사(axiom audit).
;;; Lean-MLIR 이 `#print axioms` 로 공리 의존을 빌드 시점에 고정하는 규율의 DLM 판.
;;; 증명 트리는 (given id) 또는 (pr n subst children). 감사는 "관측 사실 밖에 의존하지 않는가"만 본다.
(define-function p-deps (p acc)
  (cond
    ((not (pair? p)) acc)
    ((equal (car p) 'given)
     (let ((id (car (cdr p)))) (if (l-member? id acc) acc (l-append acc (list id)))))
    ((equal (car p) 'pr) (p-deps (l-nth p 3) acc))
    (else (p-deps (car p) (p-deps (cdr p) acc)))))
;;; 관측 id 집합의 부분집합인가
(define-function audit? (proof observed)
  (not (l-any? [(not (l-member? _ observed))] (p-deps proof ()))))

;;; ---- 0486: 인코딩 계약과 엄격 감사 ----
(define-function p-shape? (p)
  (if (not (pair? p)) false
      (if (equal (car p) 'given)
          (if (pair? (cdr p)) (if (pair? (cdr (cdr p))) false true) false)
          (if (equal (car p) 'pr)
              (if (pair? (l-nth p 3))
                  (let ((cur (l-nth p 3)) (ok true))
                    (while (and (pair? cur) ok)
                      (if (not (p-shape? (car cur))) (set ok false))
                      (set cur (cdr cur)))
                    ok)
                  false)
              false))))
;;; 엄격 감사: (ok deps) | (invalid why) | (rejected deps)
(define-function audit-strict (proof observed)
  (if (not (p-shape? proof)) (list 'invalid 'shape)
      (let ((ds (p-deps proof ())))
        (if (not (pair? ds)) (list 'invalid 'no-deps)
            (if (l-any? [(not (l-member? _ observed))] ds)
                (list 'rejected ds)
                (list 'ok ds))))))
