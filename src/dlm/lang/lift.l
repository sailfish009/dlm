;;; lift.l — 클래스 승격(LIFT_CLASS): 열거된 구성원의 공통 속성을 클래스 규칙으로 승격.
;;;
;;; 규칙: 증거(양성 구성원) >= 3 이고 음성 구성원이 없을 때만 승격한다.
;;;       P(x) :- isa(x, C).
;;; 승격은 후보일 뿐이며, 질의는 커널 증명(p-prove + p-proof-check)을 통과해야 한다.
;;; 강제 승격 대조: 음성 구성원이 있는 클래스도 승격하면 금지 원자와 충돌한다(과잉 일반화).
;;;
;;; 선행 조건: logic.l, infer.l, proof.l, neg.l.

(define *lift-classes* ())
(define *lift-queries* ())

(define-function lt-assoc (k rows)
  (if (not (pair? rows)) () (if (equal k (car (car rows))) (car rows) (lt-assoc k (cdr rows)))))
(define-function lt-pred (rec) (car (cdr rec)))
(define-function lt-pred-sym (rec) (string->symbol (lt-pred rec)))
(define-function lt-members (rec) (car (cdr (cdr rec))))
(define-function lt-pos (rec) (car (cdr (cdr (cdr rec)))))
(define-function lt-neg (rec) (car (cdr (cdr (cdr (cdr rec))))))
(define-function lt-eligible? (rec)
  (and (>= (l-len (lt-pos rec)) 3) (not (pair? (lt-neg rec)))))

(define-function lt-rule (rec)
  (l-rule (l-atom (lt-pred-sym rec) (list (l-var 'x)))
          (list (l-atom 'isa (list (l-var 'x) (car rec))))))

(define-function lt-isa-facts (class ms acc)
  (if (not (pair? ms)) acc
    (lt-isa-facts class (cdr ms)
      (l-append acc (list (l-fact (concat-strings "i" (car ms)) (l-atom 'isa (list (car ms) class))))))))
(define-function lt-pos-facts (pred ms acc)
  (if (not (pair? ms)) acc
    (lt-pos-facts pred (cdr ms)
      (l-append acc (list (l-fact (concat-strings "p" (car ms)) (l-atom pred (list (car ms)))))))))

(define-function lt-run (rec new)
  (if (not (lt-eligible? rec))
    (list 0 0 0)
    (let* ((class (car rec)) (pred (lt-pred-sym rec))
           (facts (l-append (lt-isa-facts class (l-append (lt-members rec) (list new)) ())
                             (lt-pos-facts pred (lt-pos rec) ())))
           (rules (list (lt-rule rec)))
           (goal (l-atom pred (list new)))
           (r (p-prove facts rules goal 4000))
           (pr (l-nth r 2)))
      (list 1
            (if (l-lookup goal (l-nth (l-close facts rules 4000) 1)) 1 0)
            (if (and (equal (l-nth r 1) 'proof) (p-proof-check facts rules goal pr)) 1 0)))))

(define-function lt-neg-ground1 (pred ms acc)
  (if (not (pair? ms)) acc
    (lt-neg-ground1 pred (cdr ms) (cons (list 'not (l-atom pred (list (car ms)))) acc))))

;; 음성 구성원 선언 → (not (P m))
(define-function lt-neg-ground (rec new)
  (lt-neg-ground1 (lt-pred-sym rec) (lt-neg rec) ()))
;; 강제 승격: eligible 무시. 금지 원자와의 충돌 수를 센다.
(define-function lt-force-conflicts (rec new)
  (let* ((class (car rec)) (pred (lt-pred-sym rec))
         (facts (l-append (lt-isa-facts class (l-append (lt-members rec) (list new)) ())
                           (lt-pos-facts pred (lt-pos rec) ())))
         (negs (lt-neg-ground rec new)))
    (l-len (n-conflicts (l-nth (n-close facts (list (lt-rule rec)) 4000) 1) negs ()))))

(define-function lt-show (i classes acc)
  (if (not (pair? classes)) acc
    (let* ((rec (car classes)) (class (car rec))
           (q (lt-assoc class *lift-queries*))
           (new (car (cdr q)))
           (res (lt-run rec new)))
      (print "LIFT " class " eligible=" (if (lt-eligible? rec) 1 0)
             " lifted=" (l-nth res 0) " derived=" (l-nth res 1) " proof=" (l-nth res 2) "\n")
      (lt-show (+ i 1) (cdr classes) (+ acc (l-nth res 0))))))


(define-function lt-main ()
  (let ((n (lt-show 0 *lift-classes* 0))
        (mach (lt-assoc "machine" *lift-classes*))
        (plant (lt-assoc "plant" *lift-classes*)))
    (print "LIFT-SUM lifted=" n "/" (l-len *lift-classes*) "\n")
    (print "CONTROL machine-force-fp=" (lt-force-conflicts mach "drill")
           " plant-force-fp=" (lt-force-conflicts plant "moss") "\n"))
  (print "END\n"))