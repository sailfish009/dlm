;;; p2_maru.l — P2 연상 기억의 Maru 구현: (rel,a) 인덱스 버킷 + 예산(B=16) 질의.
;;; 입력: C 가 방출한 (define p2-facts ...) (define p2-cues ...)
;;; 출력: `Q rel a n b1 .. bn` — C 의 --emit-queries 와 **바이트 동일**해야 한다(P4).
;;; 단서: 버킷은 (rel,a) 로 색인하고 답 리스트는 오름차순 유지(삽입 정렬).
(define-function p2-nth (l k) (while (> k 0) (set l (cdr l)) (set k (- k 1))) (car l))
(define-function p2-len (l) (let ((c l) (n 0)) (while (pair? c) (set n (+ n 1)) (set c (cdr c))) n))

;; 오름차순 삽입 (중복 제거)
(define-function p2-ins (x l)
  (if (pair? l)
      (if (= (car l) x) l
        (if (< (car l) x) (cons (car l) (p2-ins x (cdr l))) (cons x l)))
    (list x)))

;; alist: key -> 답 리스트
(define-function p2-assoc (k al) (if (pair? al) (if (= (car (car al)) k) (car al) (p2-assoc k (cdr al))) ()))
(define-function p2-put (k x al)
  (if (pair? al)
      (if (= (car (car al)) k)
          (cons (cons k (p2-ins x (cdr (car al)))) (cdr al))
        (cons (car al) (p2-put k x (cdr al))))
    (list (cons k (list x)))))

;; 인덱스 구축: 사실 1건당 순회 1회(build ops 로 별도 보고)
(define-function p2-build (fs al ops)
  (if (pair? fs)
      (let ((f (car fs)) (k 0))
        (set k (+ (* (p2-nth f 0) 32) (p2-nth f 1)))
        (let ((al2 (p2-put k (p2-nth f 2) al)))
          (p2-build (cdr fs) al2 (+ ops 1))))
    (list al ops)))

;; 질의: 버킷 헤드 1회 + 리스트 읽기(예산 B). 답 수 n 반환과 함께 풀을 돌려준다.
(define-function p2-bucket (k al) (let ((e (p2-assoc k al))) (if (pair? e) (cdr e) ())))
(define-function p2-take (l B used)   ;; used = 이미 쓴 예산(헤드 1)
  (if (and (pair? l) (< used B)) (cons (car l) (p2-take (cdr l) B (+ used 1))) ()))

(define-function p2-queries (qs al)
  (let ((c qs) (k 0) (pool ()) (used 0))
    (while (pair? c)
      (let ((q (car c)))
        (set k (+ (* (p2-nth q 0) 32) (p2-nth q 1)))
        (set used 1)
        (set pool (p2-take (p2-bucket k al) 16 used))
        (print "Q " (p2-nth q 0) " " (p2-nth q 1) " " (p2-len pool))
        (let ((p pool)) (while (pair? p) (print " " (car p)) (set p (cdr p))))
        (print "\n"))
      (set c (cdr c)))
  0))

(let ((r (p2-build p2-facts () 0)))
  (let ((al (p2-nth r 0)) (ops (p2-nth r 1)))
    (print "P2-MARU-BUILD index_build_ops=" ops " entries=" (p2-len al) "\n")
    (p2-queries p2-cues al)))