;;; p1_maru.l — P1 지각 접지의 Maru 추출기 (C 기준 구현과 동일 알고리즘).
;;; 입력: C 가 방출한 (define p1-worlds (list (list W H cells... ax ay gx gy) ...))
;;; 출력: 원자 라인 `A kind x y arg` — C 의 --emit-atoms 와 **바이트 동일**해야 한다(P4 계약).
;;; 사용: maru boot.l out/worlds.l p1_maru.l > out/atoms_maru.txt
(define-function p1-nth (l k) (while (> k 0) (set l (cdr l)) (set k (- k 1))) (car l))
(define-function p1-len (l) (let ((c l) (n 0)) (while (pair? c) (set n (+ n 1)) (set c (cdr c))) n))
(define-function p1-mod (a b) (- a (* b (/ a b))))
(define-function p1-set-nth (l k v)
  (if (= k 0) (cons v (cdr l)) (cons (car l) (p1-set-nth (cdr l) (- k 1) v))))
(define-function p1-mk (n v) (let ((r ()) (i 0)) (while (< i n) (set r (cons v r)) (set i (+ i 1))) r))

;; 경계는 벽으로 취급(C 와 동일)
(define-function p1-wall? (cells x y w h)
  (if (< x 0) 1
    (if (< y 0) 1
      (if (< (- w 1) x) 1
        (if (< (- h 1) y) 1
          (if (= 1 (p1-nth cells (+ (* y w) x))) 1 0))))))

(define-function p1-nearwall (cells x y w h)
  (if (= 1 (p1-wall? cells (+ x 1) y w h)) 1
    (if (= 1 (p1-wall? cells (- x 1) y w h)) 1
      (if (= 1 (p1-wall? cells x (+ y 1) w h)) 1
        (if (= 1 (p1-wall? cells x (- y 1) w h)) 1 0)))))

;; 4-이웃 BFS 최단거리(도달 불가면 -1). 리스트만 사용(배열 없음).
(define-function p1-bfs (cells w h ax ay gx gy)
  (let ((n (* w h)) (dist ()) (q ()) (qh 0) (qt 0) (found -1) (start 0) (goal 0))
    (set dist (p1-mk n -1))
    (set start (+ (* ay w) ax))
    (set goal (+ (* gy w) gx))
    (set dist (p1-set-nth dist start 0))
    (set q (list start)) (set qt 1)
    (while (< qh qt)
      (let ((v (p1-nth q qh)) (x 0) (y 0) (d 0) (k 0))
        (set qh (+ qh 1))
        (set x (p1-mod v w))
        (set y (/ (- v (p1-mod v w)) w))
        (set d (p1-nth dist v))
        (if (= v goal) (if (< found 0) (set found d) 0) 0)
        (while (< k 4)
          (let ((nx (+ x (p1-nth (list 1 -1 0 0) k)))
                (ny (+ y (p1-nth (list 0 0 1 -1) k)))
                (u 0))
            (if (= 0 (p1-wall? cells nx ny w h))
                (begin
                  (set u (+ (* ny w) nx))
                  (if (= -1 (p1-nth dist u))
                      (begin (set dist (p1-set-nth dist u (+ d 1)))
                             (set q (concat-list q (list u)))
                             (set qt (+ qt 1)))
                      0))
                0))
          (set k (+ k 1))))
      )
    found))

(define-function p1-world (cells w h ax ay gx gy)
  (let ((y 0) (x 0) (L 0))
    (while (< y h)
      (set x 0)
      (while (< x w)
        (print "A 0 " x " " y " " (p1-nth cells (+ (* y w) x)) "\n")
        (set x (+ x 1)))
      (set y (+ y 1)))
    (print "A 1 " ax " " ay " 0\n")
    (print "A 2 " gx " " gy " 0\n")
    (if (= 1 (p1-nearwall cells ax ay w h)) (print "A 3 " ax " " ay " 0\n") 0)
    (if (= 1 (p1-nearwall cells gx gy w h)) (print "A 4 " gx " " gy " 1\n") 0)
    (set L (p1-bfs cells w h ax ay gx gy))
    (print "A 5 0 0 " (if (< L 0) 0 1) "\n")
    (print "A 6 0 0 " L "\n")
    0))

(define-function p1-run (ws)
  (let ((c ws))
    (while (pair? c)
      (let ((wd (car c)) (cells ()) (w 0) (h 0) (i 0) (ax 0) (ay 0) (gx 0) (gy 0) (n 0))
        (set w (p1-nth wd 0))
        (set h (p1-nth wd 1))
        (set n (* w h))
        (set cells ())
        (set i 0)
        (while (< i n) (set cells (concat-list cells (list (p1-nth wd (+ 2 i))))) (set i (+ i 1)))
        (set ax (p1-nth wd (+ 2 n)))
        (set ay (p1-nth wd (+ 3 n)))
        (set gx (p1-nth wd (+ 4 n)))
        (set gy (p1-nth wd (+ 5 n)))
        (p1-world cells w h ax ay gx gy))
      (set c (cdr c))))
  0)

(p1-run p1-worlds)