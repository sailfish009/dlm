;;; rt_check.l — 0425: route 폐포의 Maru 독립 재계산.
;;;
;;; C 가 방출한 rt-adj(16×16 인접 행) 만 읽어 BFS 로 도달 쌍 수를 다시 센다.
;;; 리스트·정수만 사용. 부동소수 없음.

(define-function rt-nth (xs i) (if (= i 0) (car xs) (rt-nth (cdr xs) (- i 1))))
(define-function rt-len (xs) (if (not (pair? xs)) 0 (+ 1 (rt-len (cdr xs)))))
(define-function rt-mem (x xs) (if (not (pair? xs)) 0 (if (= x (car xs)) 1 (rt-mem x (cdr xs)))))

(define-function rt-neighbors (row i acc)
  (if (not (pair? row)) acc
      (rt-neighbors (cdr row) (+ i 1) (if (= (car row) 1) (cons i acc) acc))))

(define-function rt-union (a b)
  (if (not (pair? a)) b
      (rt-union (cdr a) (if (= 1 (rt-mem (car a) b)) b (cons (car a) b)))))

(define-function rt-bfs (front seen adj)
  (if (not (pair? front)) seen
      (if (= 1 (rt-mem (car front) seen))
          (rt-bfs (cdr front) seen adj)
          (rt-bfs (rt-union (cdr front) (rt-neighbors (rt-nth adj (car front)) 0 ()))
                  (cons (car front) seen) adj))))

(define-function rt-from (s adj total)
  (if (= s 16) total
      (let ((seen (rt-bfs (list s) () adj)))
        (rt-from (+ s 1) adj (+ total (- (rt-len seen) 1))))))

(define-function rt-check (got)
  (print "RT-MARU reach=" got "\n")
  (if (= got rt-expect) (print "RT-PARITY-PASS\n") (print "RT-PARITY-FAIL\n")))

(rt-check (rt-from 0 rt-adj 0))
;;; 랭커 추론 패리티(감사 지적 1.4): 특징 내적 + argmax 를 Maru 에서 다시 계산한다.
(define-function rt-dot (w f acc)
  (if (not (pair? w)) acc (rt-dot (cdr w) (cdr f) (+ acc (* (car w) (car f))))))

(define-function rt-argmax (rows w bias best bi i)
  (if (not (pair? rows)) (list best bi)
      (let ((s (+ bias (rt-dot w (car rows) 0))))
        (if (> s best)
            (rt-argmax (cdr rows) w bias s i (+ i 1))
            (rt-argmax (cdr rows) w bias best bi (+ i 1))))))

(define-function rt-check-pick (r)
  (let ((bi (car (cdr r))))
    (print "RT-MARU-PICK pick=" bi " expect=" rt-pick "\n")
    (if (= bi rt-pick) (print "RT-PICK-PASS\n") (print "RT-PICK-FAIL\n"))))

(rt-check-pick (rt-argmax rt-feats rt-w rt-bias -1000000000 -1 0))
