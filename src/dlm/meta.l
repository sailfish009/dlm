;;; meta.l — dlm 0.0482: 이론 -> 이론 변환기(일급 메타프로그램). 순수·결정적.
;;; MPL(Rule et al. 2024)의 요지: 프로그램을 고치는 프로그램을 1급으로 두고 그 공간을 탐색한다.
;;; 여기 구현하는 것은 최소 부분집합이다: memorize, lg(anti-unify), delete.
;;; 주의: LGG 를 **사실**로 넣으면 과잉일반화다(모든 개체를 덮는다). 이 버전은 그 도달 범위를 측정하고
;;; 한계를 기록한다. 억제 항(이중 복잡도)은 ③에서 다룰 대상이며 여기서는 구현하지 않는다.

(define meta-var-counter 0)
(define-function meta-reset () (set meta-var-counter 0))
(define-function meta-fresh ()
  (set meta-var-counter (+ meta-var-counter 1))
  (l-var (string->symbol (concat-strings "g" (number->string meta-var-counter)))))
(define-function meta-rev (xs acc)
  (if (not (pair? xs)) acc (meta-rev (cdr xs) (cons (car xs) acc))))
(define-function meta-pair->var (a b tbl)
  (if (not (pair? tbl)) false
      (if (and (equal a (car (car (car tbl)))) (equal b (cdr (car (car tbl)))))
          (car tbl) false)))
;;; 한 위치의 LGG. 같은 (a,b) 쌍은 같은 변수를 재사용한다.
(define-function meta-lg2 (a b tbl)
  (let ((hit (meta-pair->var a b tbl)))
    (if hit (list (cdr hit) tbl)
        (if (equal a b) (list a tbl)
            (let ((v (meta-fresh)))
              (list v (cons (cons (cons a b) v) tbl)))))))
(define-function meta-lg-args (as bs tbl acc)
  (if (not (pair? as)) (list (meta-rev acc ()) tbl)
      (let ((r (meta-lg2 (car as) (car bs) tbl)))
        (meta-lg-args (cdr as) (cdr bs) (car (cdr r)) (cons (car r) acc)))))
;;; 두 원자의 LGG -> (ok atom) | (no-lg)
(define-function meta-lg (a b)
  (meta-reset)
  (if (not (and (bd-atom? a) (bd-atom? b))) (list 'rejected 'type)
  (if (not (equal (l-pred a) (l-pred b))) (list 'no-lg)
      (let ((r (meta-lg-args (l-args a) (l-args b) () ())))
        (list 'ok (l-atom (l-pred a) (car r)))))))

;;; 항상 참인 표식 사실(일반화 규칙의 최소 몸체)
(define meta-true-fact (l-fact "mt0" (l-atom 'mt-true ())))

;;; 이론 = (theory facts rules)
(define-function meta-theory (fs rs) (list 'theory fs rs))
(define-function meta-facts (th) (l-nth th 1))
(define-function meta-rules (th) (l-nth th 2))

;;; 메타프로그램 = ((op arg) ...) 의 리스트. 결정적으로 축약된다.
(define-function meta-run (prog th)
  (if (not (pair? prog)) th
      (let* ((step (car prog)) (op (car step)) (arg (car (cdr step))))
        (cond
          ((equal op 'memorize)
           (meta-run (cdr prog) (meta-theory (l-append (meta-facts th) arg) (meta-rules th))))
          ((equal op 'lg)
           ;; 일반화는 **규칙**이어야 한다: 사실은 ground 키 조회라 변수 머리가 매칭되지 않는다.
           ;; 몸체는 항상 참인 표식 사실 하나로 둔다(도달 범위 측정용 최소형).
           (let ((r (meta-lg (car arg) (car (cdr arg)))))
             (if (not (equal (car r) 'ok)) (meta-run (cdr prog) th)
                 (meta-run (cdr prog)
                           (meta-theory (l-append (meta-facts th) (list meta-true-fact))
                                        (l-append (meta-rules th)
                                                  (list (l-rule (car (cdr r))
                                                                (list (l-atom 'mt-true ()))))))))))
          ((equal op 'delete)
           (meta-run (cdr prog)
                     (meta-theory (l-filter (lambda (x) (not (equal x arg))) (meta-facts th))
                                  (l-filter (lambda (x) (not (equal x arg))) (meta-rules th)))))
          (else th)))))

;;; ---- 0483: 이중 복잡도 (축약 이론 비용 + 메타프로그램 비용) ----
(define-function meta-len (xs) (let ((n 0) (c xs)) (while (pair? c) (set n (+ n 1)) (set c (cdr c))) n))
(define-function meta-cost (th prog)
  (let ((fs (meta-len (meta-facts th)))
        (rs (meta-rules th))
        (ms (meta-len prog)))
    (let ((lits 0) (c rs))
      (while (pair? c) (set lits (+ lits (meta-len (l-body (car c))))) (set c (cdr c)))
      (+ fs (meta-len rs) lits ms))))
(define-function meta-coverage (th goals)
  (let ((n 0) (c goals))
    (while (pair? c)
      (if (equal (car (deduce-query (meta-facts th) (meta-rules th) (car c) 20000)) 'ok)
          (set n (+ n 1)))
      (set c (cdr c)))
    n))
(define-function meta-score (th prog goals lam) (- (meta-coverage th goals) (* lam (meta-cost th prog))))
;;; 후보 중 최고 점수 선택. 동점이면 먼저 온 후보.
(define-function meta-select (cands goals lam acc)
  (if (not (pair? cands)) acc
      (let* ((c (car cands)) (sc (meta-score (car c) (car (cdr (cdr c))) goals lam)))
        (if (or (not (pair? acc)) (> sc (car acc)))
            (meta-select (cdr cands) goals lam (list sc (car (cdr (car c)))))
            (meta-select (cdr cands) goals lam acc)))))

;;; ---- 0483 정정: 유리수 lambda 는 정수 스케일로 표현된다 ----
;;; Maru 에는 소수 리터럴이 없지만(0.25 는 두 토큰), 비율 비교는 cov*den - num*cost 로 정확히 표현된다.
(define-function meta-score-rat (th prog goals num den)
  (- (* (meta-coverage th goals) den) (* num (meta-cost th prog))))
(define-function meta-select-rat (cands goals num den acc)
  (if (not (pair? cands)) acc
      (let* ((c (car cands)) (sc (meta-score-rat (car c) (car (cdr (cdr c))) goals num den)))
        (if (or (not (pair? acc)) (> sc (car acc)))
            (meta-select-rat (cdr cands) goals num den (list sc (car (cdr (car c)))))
            (meta-select-rat (cdr cands) goals num den acc)))))

;;; ---- 0498: compose — 몸체 조건 합성. 0497 이 측정한 부재 연산자 ----
;;; 입력에서 파생한다: 머리 술어 = 반례(금지 원자)의 술어, 몸체 술어 = 사실 스트림의 술어.
(define-function meta-preds (as acc)
  (if (not (pair? as)) acc
      (let ((p (l-pred (car as))))
        (meta-preds (cdr as) (if (l-member? p acc) acc (l-append acc (list p)))))))
;;; 한 (p1,p2) 쌍에 대해 결합패턴 3종. 패턴마다 변수 객체를 새로 만든다.
(define-function meta-compose-pair (hpred p1 p2)
  (let ((out ()))
    (list-do j (list 0 1 2)
      (let* ((x (list 'var (string->symbol (concat-strings "cx" (number->string j)))))
             (y (list 'var (string->symbol (concat-strings "cy" (number->string j)))))
             (z (list 'var (string->symbol (concat-strings "cz" (number->string j)))))
             (a (l-atom p1 (list x y)))
             (b (if (= j 0) (l-atom p2 (list y z))
                    (if (= j 1) (l-atom p2 (list x z))
                        (l-atom p2 (list z y))))))
        (set out (l-append out (list (l-rule (l-atom hpred (list x z)) (list a b)))))))
    out))
(define-function meta-compose (hpred bpreds)
  (let ((out ()))
    (list-do b1 bpreds
      (list-do b2 bpreds
        (set out (l-append out (meta-compose-pair hpred b1 b2)))))
    out))

;;; ---- 0499: 폐포 차집합. 후보 규칙 사이에서 갈리는 원자를 찾는 데 쓴다 ----
;;; (meta-diff as bs) = as 의 원자 중 bs 에 없는 것 (as \ bs).
(define-function meta-diff (as bs)
  (if (not (pair? as)) ()
      (if (l-member? (car as) bs) (meta-diff (cdr as) bs)
          (cons (car as) (meta-diff (cdr as) bs)))))
