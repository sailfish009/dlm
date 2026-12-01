;;; policy.l — dlm 0.0285: 학습된 정책/규칙을 커널 위에서 실행한다.
;;;
;;; W1 규칙: rec(id, b0..b29) 사실 하나가 요청이고,
;;;   malig(R) :- rec(R, ...)  (규칙이 지정한 위치만 상수, 나머지는 변수)
;;;   요청이 malig를 도출하면 0(malignant), 아니면 1(benign).
;;; 규칙 집합은 외부에서 RSPECS = ((pos bin) ...)의 리스트로 주입한다.

(define-function p-arg (conds i)
  (let ((p (l-assoc i conds)))
    (if p (l-nth p 1)
        (list 'var (string->symbol (concat-strings "v" (number->string i)))))))

(define-function p-args (conds i n)
  (if (equal i n) ()
      (cons (p-arg conds i) (p-args conds (+ i 1) n))))

(define-function p-rule (spec)
  (let* ((r (list 'var 'r))
         (conds (l-nth spec 1))
         (body (l-atom 'rec (cons r (p-args conds 0 30)))))
    (l-rule (l-atom 'malig (list r)) (list body))))

(define-function p-rules (specs)
  (if specs (cons (p-rule (car specs)) (p-rules (cdr specs))) ()))

(define-function p-facts (reqs)
  (if reqs
      (cons (l-fact (car (car reqs)) (l-atom 'rec (car reqs)))
            (p-facts (cdr reqs)))
      ()))

(define-function p-pred (tbl rid)
  (if (pair? (l-lookup (l-atom 'malig (list rid)) tbl)) 0 1))

(define-function p-len (xs) (if xs (+ 1 (p-len (cdr xs))) 0))

(define-function p-pred-of (pred tbl rid)
  (if (pair? (l-lookup (l-atom pred (list rid)) tbl)) 0 1))
