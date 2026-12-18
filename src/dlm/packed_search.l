;;; packed_search.l — dlm 0.0558: Maru v0.0002 packed 3D cell arena,
;;; kernel-verdict Q16 weight learning, sparse active index, checkpoint, trail.
(define-packed-grid DLM-PCELL ((w q16) (visits i32) (hits i32) (flag i32)))

(define-function pcell-arena? (a)
  (if (pair? a) (equal (car a) 'pcell-arena) false))
(define-function pcell-grid (a) (l-nth a 1))
(define-function pcell-bs (a) (l-nth a 2))
(define-function pcell-hash (a) (l-nth a 3))

(define-function pcell-make (w h d expected-active)
  (let* ((g (DLM-PCELL-new w h d))
         (bs (bitset-new (* w h d)))
         (hh (hash-new (if (< expected-active 8) 8 expected-active))))
    (list 'pcell-arena g bs hh)))

(define-function pcell-index (a i j k)
  (packed-grid-index (pcell-grid a) i j k))

(define-function pcell-activate! (a i j k)
  (let ((idx (pcell-index a i j k)))
    (DLM-PCELL-set! (pcell-grid a) i j k 'flag 1)
    (bitset-set! (pcell-bs a) idx)
    (hash-put! (pcell-hash a) idx 1)
    idx))

(define-function pcell-active? (a i j k)
  (bitset-test (pcell-bs a) (pcell-index a i j k)))

(define-function pcell-active-count (a)
  (bitset-count (pcell-bs a)))

(define-function pcell-lookup (a i j k)
  (hash-get (pcell-hash a) (pcell-index a i j k)))

(define-function pcell-active-cells (a)
  (let* ((bs (pcell-bs a))
         (g (pcell-grid a))
         (w (packed-grid-w g))
         (h (packed-grid-h g))
         (n (packed-grid-n g))
         (cur (bitset-first bs))
         (out ()))
    (while (>= cur 0)
      (let* ((x (- cur (* (/ cur w) w)))
             (rest (/ cur w))
             (y (- rest (* (/ rest h) h)))
             (z (/ rest h)))
        (set out (l-append out (list (list x y z)))))
      (set cur (bitset-next bs cur)))
    out))

(define-function pcell-w (a i j k)
  (DLM-PCELL-ref (pcell-grid a) i j k 'w))

(define-function pcell-w-set! (a i j k v)
  (DLM-PCELL-set! (pcell-grid a) i j k 'w v))

(define-function pcell-visits (a i j k)
  (DLM-PCELL-ref (pcell-grid a) i j k 'visits))

(define-function pcell-hits (a i j k)
  (DLM-PCELL-ref (pcell-grid a) i j k 'hits))

(define-function pcell-verdict! (a i j k accepted?)
  (let* ((g (pcell-grid a))
         (oldw (DLM-PCELL-ref g i j k 'w))
         (vis (+ 1 (DLM-PCELL-ref g i j k 'visits)))
         (hits (+ (if accepted? 1 0) (DLM-PCELL-ref g i j k 'hits)))
         (neww (+ oldw (if accepted? 65536 -65536))))
    (DLM-PCELL-set! g i j k 'visits vis)
    (DLM-PCELL-set! g i j k 'hits hits)
    (DLM-PCELL-set! g i j k 'w neww)
    neww))

(define-function pcell-trail-w-set! (a i j k v)
  (trail-grid-set! (pcell-grid a) i j k 'w v))

(define-function pcell-save (a path)
  (packed-grid-save path (pcell-grid a)))

(define-function pcell-load (w h d expected-active path)
  (let ((g (packed-grid-load 'DLM-PCELL path)))
    (if (not (equal (car g) 'packed-grid))
        g
      (if (or (!= w (packed-grid-w g)) (!= h (packed-grid-h g)) (!= d (packed-grid-d g)))
          (list 'error 'dims-mismatch (packed-grid-w g) (packed-grid-h g) (packed-grid-d g))
        (let* ((bs (bitset-new (packed-grid-n g)))
               (cnt (packed-grid-collect-active! g 'flag (bitset-mb bs)))
               (hh (hash-new (if (< expected-active 8) 8 expected-active)))
               (a (list 'pcell-arena g bs hh))
               (cells (pcell-active-cells a))
               (cur cells))
          (while (pair? cur)
            (let ((c (car cur)))
              (hash-put! hh (pcell-index a (car c) (car (cdr c)) (car (cdr (cdr c)))) 1))
            (set cur (cdr cur)))
          a)))))


;;; balanced decision-tree dispatch (Maru v0.0002 dectree) over kernel verdict tags
(define-function pcell-accepted? (verdict-tag)
  (match-dt verdict-tag
    (accept true)
    (reject false)
    (exhausted false)
    (invalid false)
    (_ false)))

(define-function pcell-train-verdict! (a i j k verdict-tag)
  (pcell-verdict! a i j k (pcell-accepted? verdict-tag)))

(define-function pcell-active-memory-bytes (a)
  (* (packed-grid-n (pcell-grid a)) (packed-grid-stride (pcell-grid a))))
