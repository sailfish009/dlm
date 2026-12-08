;; basis_gen 상태: 세계 1, 가드 후
(define bg-n 8)
(define bg-guard 1)
(define bg-cls (list 0 1 2 3 0 1 2 3))
(define bg-deg (list 2 4 4 5 2 1 3 3))
(define bg-edges (list (list 0 2) (list 0 7) (list 1 2) (list 1 3) (list 1 6) (list 1 7) (list 2 0) (list 2 3) (list 2 5) (list 2 6) (list 3 0) (list 3 1) (list 3 4) (list 3 5) (list 3 7) (list 4 5) (list 4 6) (list 5 0) (list 6 0) (list 6 3) (list 6 5) (list 7 0) (list 7 1) (list 7 2)))
(define bg-receipts (list (list 0 2) (list 0 7) (list 4 5) (list 4 6) (list 0 2)))
(define bg-preserved 20)
(define bg-true-total 20)
;;; bg_check.l — 0414 G2 영수증 오라클 (Maru 독립 재계산).
;;; 입력: basis_gen --emit 이 만든 상태(bg-n, bg-guard, bg-cls, bg-deg, bg-edges, bg-receipts,
;;;        bg-preserved, bg-true-total).
;;; 재계산:
;;;   1) 가드 후 유도 집합 T 를 다시 계산한다(에지 + 차단 술어).
;;;   2) 영수증 집합 == {E 쌍 중 개정 후 비유도} , 각 1회(중복 금지, 근거 없는 영수증 금지).
;;;   3) 보존 수 == 비클래스(cls!=0) E 쌍 중 유도되는 수 == bg-preserved, 전체 == bg-true-total.
;;; Maru 트랩: 정수 0 은 참이다. 모든 분기는 (= 1 x) 로만 한다(0409 감사 C3 계승).
(define bg-nth)
(define bg-member)
(define bg-len)
(define bg-cls-of)
(define bg-deg-of)
(define bg-blk)
(define-function bg-nth (l k) (while (> k 0) (set l (cdr l)) (set k (- k 1))) (car l))
(define-function bg-len (l) (let ((c l) (n 0)) (while (pair? c) (set n (+ n 1)) (set c (cdr c))) n))
(define-function bg-member (a b l)
  (if (pair? l) (if (and (= (car (car l)) a) (= (bg-nth (car l) 1) b)) 1 (bg-member a b (cdr l))) 0))
(define-function bg-cls-of (x) (bg-nth bg-cls x))
(define-function bg-deg-of (x) (bg-nth bg-deg x))

;; 차단 술어: 0 none,1 cls==0,2 cls==1,3 cls==2,4 cls==3,5 cls!=0,6 deg>=2,7 deg<2,8 true,9 false
(define-function bg-blk (x)
  (let ((c (bg-cls-of x)) (d (bg-deg-of x)))
    (if (= bg-guard 0) 0
      (if (= bg-guard 1) (if (= c 0) 1 0)
        (if (= bg-guard 2) (if (= c 1) 1 0)
          (if (= bg-guard 3) (if (= c 2) 1 0)
            (if (= bg-guard 4) (if (= c 3) 1 0)
              (if (= bg-guard 5) (if (= c 0) 0 1)
                (if (= bg-guard 6) (if (< d 2) 0 1)
                  (if (= bg-guard 7) (if (< d 2) 1 0)
                    (if (= bg-guard 8) 1 0)))))))))))

(define-function bg-derivable (a b)
  (if (= 1 (bg-member a b bg-edges))
      (if (= 0 (bg-blk a)) 1 0)
    0))

(define-function bg-run ()
  (let ((rs bg-receipts) (nrep (bg-len bg-receipts)) (dup 0) (bad 0) (missing 0)
        (want ()) (got ()) (pres 0) (tot 0) (unsound 0))
    ;; 기대 영수증 집합
    (let ((es bg-edges))
      (while (pair? es)
        (let ((a (bg-nth (car es) 0)) (b (bg-nth (car es) 1)))
          (if (= 0 (bg-derivable a b)) (set want (cons (list a b) want)) 0)
          (if (= 0 (bg-cls-of a))
              (if (= 1 (bg-derivable a b)) (set unsound (+ unsound 1)) 0)
            (begin (set tot (+ tot 1))
                   (if (= 1 (bg-derivable a b)) (set pres (+ pres 1)) 0))))
        (set es (cdr es))))
    ;; 영수증 목록 검사: 중복 / 근거 없음
    (let ((c rs))
      (while (pair? c)
        (let ((a (bg-nth (car c) 0)) (b (bg-nth (car c) 1)))
          (if (= 1 (bg-member a b (cdr c))) (set dup (+ dup 1)) 0)
          (if (= 1 (bg-member a b bg-edges)) (if (= 0 (bg-derivable a b)) 0 (set bad (+ bad 1))) (set bad (+ bad 1))))
        (set c (cdr c))))
    ;; 누락
    (let ((wl want))
      (while (pair? wl)
        (if (= 0 (bg-member (bg-nth (car wl) 0) (bg-nth (car wl) 1) bg-receipts)) (set missing (+ missing 1)) 0)
        (set wl (cdr wl))))
    (print "BG-MARU guard=" bg-guard " receipts=" nrep "/" (bg-len want)
           " dup=" dup " ungrounded=" bad " missing=" missing "\n")
    (print "BG-MARU-FIELDS preserved=" pres "/" tot " ledger=" bg-preserved "/" bg-true-total
           " unsound_class_atoms=" unsound "\n")
    (if (and (= dup 0) (= bad 0) (= missing 0) (= nrep (bg-len want))
             (= pres bg-preserved) (= tot bg-true-total) (= unsound 0))
        (print "BG-PARITY-PASS\n")
        (print "BG-PARITY-FAIL\n"))
  0))

(bg-run)