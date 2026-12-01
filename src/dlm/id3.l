;;; id3.l — categorical decision-tree learner (native).
(define-function i-len (xs) (if xs (+ 1 (i-len (cdr xs))) 0))

(define-function i-count (ex p n)
  (if ex
      (if (equal (l-nth (car ex) 1) NGOOD)
          (i-count (cdr ex) (+ p 1) n) (i-count (cdr ex) p (+ n 1)))
      (list p n)))

(define-function i-same (ex)
  (if (or (not ex) (not (cdr ex))) true
      (if (equal (l-nth (car ex) 1) (l-nth (l-nth ex 1) 1))
          (i-same (cdr ex)) false)))

(define-function i-sub (ex f v)
  (if ex (if (equal (l-nth (car (car ex)) f) v)
             (cons (car ex) (i-sub (cdr ex) f v))
             (i-sub (cdr ex) f v)) ()))

(define-function i-imp (ex f)
  (let ((c (i-count (i-sub ex f "x") 0 0))
        (c2 (i-count (i-sub ex f "o") 0 0))
        (c3 (i-count (i-sub ex f "b") 0 0)))
    (+ (* (car c) (l-nth c 1)) (* (car c2) (l-nth c2 1)) (* (car c3) (l-nth c3 1)))))

(define-function i-best (fs ex best bs)
  (if fs
      (let ((s (i-imp ex (car fs))))
        (if (< s bs) (i-best (cdr fs) ex (car fs) s)
            (i-best (cdr fs) ex best bs)))
      best))

(define-function i-remove (fs f)
  (if fs (if (equal (car fs) f) (cdr fs) (cons (car fs) (i-remove (cdr fs) f))) ()))

(define-function i-maj (ex)
  (let ((c (i-count ex 0 0)))
    (if (>= (car c) (l-nth c 1)) NGOOD NBAD)))

(define-function i-tree (ex fs depth)
  (if (or (i-same ex) (not fs) (> depth 4)) (i-maj ex)
      (let* ((f (i-best fs ex 0 999999999))
             (xs (i-tree (i-sub ex f "x") (i-remove fs f) (+ depth 1)))
             (os (i-tree (i-sub ex f "o") (i-remove fs f) (+ depth 1)))
             (bs (i-tree (i-sub ex f "b") (i-remove fs f) (+ depth 1))))
        (list 'node f (list (list "x" xs) (list "o" os) (list "b" bs))))))

(define-function i-pred (t r)
  (if (equal (car t) 'node)
      (let ((br (l-assoc (l-nth r (l-nth t 1)) (l-nth t 2))))
        (i-pred (l-nth br 1) r))
      t))

(define-function i-acc (t ex)
  (if ex (if (equal (i-pred t (car (car ex))) (l-nth (car ex) 1))
             (+ 1 (i-acc t (cdr ex))) (i-acc t (cdr ex))) 0))
