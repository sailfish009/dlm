;;; A 커널측 검증 (0.0319): witness 도메인 E에서 후보 공식들의 P 확장을 독립 계산.
;;; E: nodes 0,1,2 / edges {(1,0)} / neg {(1,2)}. R0 = 엣지 폐쇄.
;;; 원자: (sign pred ai bi), pred 1=edge 2=path, ai/bi: 0=z 1=x 2=y.
;;; path+ 는 R0, path- 는 관측 neg 소속으로 해석 (Python과 동일 의미).

(define-function td7-has (p lst)
  (let ((cur lst) (r 0))
    (while (pair? cur)
      (if (equal p (car cur)) (set r 1))
      (set cur (cdr cur)))
    r))

(define-function td7-nth (l k)
  (while (> k 0)
    (set l (cdr l))
    (set k (- k 1)))
  (car l))

(define-function td7-atom (sign pred ai bi env edges r0 neg)
  ;; edge: 부호 반전. path+: R0 소속. path-: 관측 neg 소속 (부호 반전 없음)
  (let ((x (td7-nth env ai)) (y (td7-nth env bi)) (v 0))
    (if (= pred 1)
        (if (= sign 1)
            (td7-has (list x y) edges)
            (if (= (td7-has (list x y) edges) 1) 0 1))
        (if (= sign 1)
            (td7-has (list x y) r0)
            (td7-has (list x y) neg)))))

(define-function td7-eval-atoms (ats env edges r0 neg)
  (let ((ok 1) (cur ats))
    (while (pair? cur)
      (let ((a (car cur)))
        (if (= ok 1)
            (if (= (td7-atom (td7-nth a 0) (td7-nth a 1) (td7-nth a 2) (td7-nth a 3)
                             env edges r0 neg) 0)
                (set ok 0))))
      (set cur (cdr cur)))
    ok))

(define-function td7-p? (formula z nodes edges r0 neg)
  (let ((found 0) (xs nodes))
    (while (and (pair? xs) (= found 0))
      (let ((ys nodes))
        (while (and (pair? ys) (= found 0))
          (let ((env (list z (car xs) (car ys))))
            (if (= (td7-eval-atoms formula env edges r0 neg) 1)
                (set found 1)))
          (set ys (cdr ys))))
      (set xs (cdr xs)))
    found))

(define-function td7-p-set (formula nodes edges r0 neg)
  (let ((out ()) (cur nodes))
    (while (pair? cur)
      (if (= (td7-p? formula (car cur) nodes edges r0 neg) 1)
          (set out (cons (car cur) out)))
      (set cur (cdr cur)))
    out))

;; 데이터: W0 (능동 선택 도메인) — n=4, edges 0->1, 1->2, neg 3->2, R0={01,12,02}
(define *td7-nodes* (list "0" "1" "2" "3"))
(define *td7-edges* (list (list "0" "1") (list "1" "2")))
(define *td7-r0* (list (list "0" "1") (list "1" "2") (list "0" "2")))
(define *td7-neg* (list (list "3" "2")))

;; f1: edge(z,x) edge(y,z) -path(y,x)
(define *td7-f1* (list (list 1 1 0 1) (list 1 1 2 0) (list -1 2 2 1)))
;; f2: edge(z,y) edge(x,z) -path(x,y)
(define *td7-f2* (list (list 1 1 0 2) (list 1 1 1 0) (list -1 2 1 2)))
;; f3: edge(x,z) path(z,y) -path(x,y)
(define *td7-f3* (list (list 1 1 1 0) (list 1 2 0 2) (list -1 2 1 2)))
;; f4: edge(y,z) path(z,x) -path(y,x)
(define *td7-f4* (list (list 1 1 2 0) (list 1 2 0 1) (list -1 2 2 1)))

(define *td7-p1* (td7-p-set *td7-f1* *td7-nodes* *td7-edges* *td7-r0* *td7-neg*))
(define *td7-p2* (td7-p-set *td7-f2* *td7-nodes* *td7-edges* *td7-r0* *td7-neg*))
(define *td7-p3* (td7-p-set *td7-f3* *td7-nodes* *td7-edges* *td7-r0* *td7-neg*))
(define *td7-p4* (td7-p-set *td7-f4* *td7-nodes* *td7-edges* *td7-r0* *td7-neg*))

(print "TD7W0-MARU n=4 edges=01,12 neg=32 | P1=" *td7-p1* " P2=" *td7-p2*
       " P3=" *td7-p3* " P4=" *td7-p4* "\n")
