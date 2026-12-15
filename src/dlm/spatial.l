;;; spatial.l — dlm 0.0506: 2D/3D 공간 라이브러리 가족.
;;; 각 라이브러리: 생성자·at·set·인덱스 불변식·이웃·fold.

;;; 정수 나눗셈(/) 기반: 뺄셈 재귀는 n=1 일 때 깊이 10001 가드를 넘는다(0506 D1)
(define-function sp-mod (a n)
  (if (< a 0)
      (let ((r (sp-mod (- a) n))) (if (= r 0) 0 (- n r)))
      (- a (* (/ a n) n))))

;;; ---------- grid2 : W x H, 행 우선 ----------
(define-function g2-new (w h init)
  (let ((a (array (* w h))) (i 0) (n (* w h)))
    (while (< i n) (set (array-at a i) init) (set i (+ i 1)))
    (list 'g2 w h a)))
(define-function g2-w (g) (l-nth g 1))
(define-function g2-h (g) (l-nth g 2))
(define-function g2-a (g) (l-nth g 3))
(define-function g2-idx (g i j) (+ (* i (g2-w g)) j))
(define-function g2-at (g i j) (array-at (g2-a g) (g2-idx g i j)))
(define-function g2-set (g i j v) (set (array-at (g2-a g) (g2-idx g i j)) v))
(define-function g2-fold (f g acc)
  (let ((i 0) (j 0) (w (g2-w g)) (h (g2-h g)))
    (while (< i h)
      (set j 0)
      (while (< j w) (set acc (f i j (g2-at g i j) acc)) (set j (+ j 1)))
      (set i (+ i 1)))
    acc))

;;; ---------- grid3 : W x H x D ----------
(define-function g3-new (w h d init)
  (let ((a (array (* w h d))) (i 0) (n (* w h d)))
    (while (< i n) (set (array-at a i) init) (set i (+ i 1)))
    (list 'g3 w h d a)))
(define-function g3-w (g) (l-nth g 1))
(define-function g3-h (g) (l-nth g 2))
(define-function g3-d (g) (l-nth g 3))
(define-function g3-a (g) (l-nth g 4))
(define-function g3-idx (g i j k) (+ (* (+ (* i (g3-h g)) j) (g3-d g)) k))
(define-function g3-at (g i j k) (array-at (g3-a g) (g3-idx g i j k)))
(define-function g3-set (g i j k v) (set (array-at (g3-a g) (g3-idx g i j k)) v))

;;; ---------- torus2 : wrap-around grid2 ----------
(define-function t2-new (w h init) (g2-new w h init))
;;; 행 i 는 h 로, 열 j 는 w 로 wrap 한다(0507: 비정방 격자에서 축이 뒤바뀌어 있었다)
(define-function t2-at (g i j) (g2-at g (sp-mod i (g2-h g)) (sp-mod j (g2-w g))))
(define-function t2-set (g i j v) (g2-set g (sp-mod i (g2-h g)) (sp-mod j (g2-w g)) v))

;;; ---------- sparse : (i j) -> value, default ----------
(define-function sp-new () ())
(define-function sp-put (s i j v) (cons (list (list i j) v) s))
(define-function sp-at (s i j dflt)
  (let ((hit (l-assoc (list i j) s))) (if (pair? hit) (car (cdr hit)) dflt)))

;;; ---------- nbhd : von Neumann / Moore ----------
(define-function nb4 (i j)
  (list (list (- i 1) j) (list (+ i 1) j) (list i (- j 1)) (list i (+ j 1))))
(define-function nb8 (i j)
  (list (list (- i 1) (- j 1)) (list (- i 1) j) (list (- i 1) (+ j 1))
        (list i (- j 1)) (list i (+ j 1))
        (list (+ i 1) (- j 1)) (list (+ i 1) j) (list (+ i 1) (+ j 1))))

;;; ---------- layer3 : grid3 의 z-평면 ----------
(define-function l3-plane (g k)
  (let ((i 0) (j 0) (out ()) (w (g3-w g)) (h (g3-h g)))
    (while (< i w)
      (set j 0)
      (while (< j h) (set out (l-append out (list (g3-at g i j k)))) (set j (+ j 1)))
      (set i (+ i 1)))
    out))

;;; ---------- matrix : R x C, 행 우선 + 열 접근 ----------
(define-function mx-new (r c init)
  (let ((a (array (* r c))) (i 0) (n (* r c)))
    (while (< i n) (set (array-at a i) init) (set i (+ i 1)))
    (list 'mx r c a)))
(define-function mx-r (m) (l-nth m 1))
(define-function mx-c (m) (l-nth m 2))
(define-function mx-a (m) (l-nth m 3))
(define-function mx-at (m i j) (array-at (mx-a m) (+ (* i (mx-c m)) j)))
(define-function mx-set (m i j v) (set (array-at (mx-a m) (+ (* i (mx-c m)) j)) v))
(define-function mx-col (m j)
  (let ((i 0) (out ()) (r (mx-r m)))
    (while (< i r) (set out (l-append out (list (mx-at m i j)))) (set i (+ i 1)))
    out))

;;; ---------- 비결정 열거 표면 + agenda ----------
(define-form choose-all (v xs . body) `(l-map (lambda (,v) ,@body) ,xs))
;;; agenda: 큐에서 하나 꺼내 step -> 새 항목 리스트. 상한 budget.
(define-function ag-run (agenda step n budget)
  (if (or (not (pair? agenda)) (>= n budget)) n
      (ag-run (l-append (cdr agenda) (step (car agenda))) step (+ n 1) budget)))
