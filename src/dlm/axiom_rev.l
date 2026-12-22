;;; axiom_rev.l — dlm 0.0572: competing axiom theories over real cached web
;;; observations; explicit proof graphs, underdetermination, negative-positive
;;; constraint revision. No single truth graph is assumed.

(define pv-axr-base ())
(define pv-axr-neg ())
(define pv-axr-pos ())
(define pv-axr-revisions 0)
(define pv-axr-last-feas ())
(define *axr-prev-repl-hook* *extra-repl-hook*)

(define *AXR-THEORIES*
  (list
    (list 'T0 0 0 0 0)   ; base only
    (list 'T1 1 0 0 1)   ; transitive_in
    (list 'T2 0 1 0 1)   ; symmetric_in
    (list 'T3 1 1 0 2)   ; transitive + symmetric
    (list 'T4 0 0 1 1))) ; blind reflexivity proposal

(define-function axr-append (xs ys)
  (if (not (pair? xs)) ys (cons (car xs) (axr-append (cdr xs) ys))))
(define-function axr-len (xs)
  (let ((n 0)) (while (pair? xs) (set n (+ n 1)) (set xs (cdr xs))) n))
(define-function axr-edge-eq? (a b)
  (and (equal (car a) (car b)) (equal (car (cdr a)) (car (cdr b)))))
(define-function axr-edge-member (e xs)
  (if (not (pair? xs)) false
      (if (axr-edge-eq? e (car xs)) true (axr-edge-member e (cdr xs)))))
(define-function axr-member (x xs)
  (if (not (pair? xs)) false
      (if (equal x (car xs)) true (axr-member x (cdr xs)))))

(define-function axr-base-loop (cur out)
  (if (not (pair? cur)) out
      (let* ((e (car cur)) (pred (l-nth e 1)) (args (l-nth e 2)))
        (if (and (equal pred 'in) (= (l-nth e 0) (l-nth e 0)) (= (l-len args) 2))
            (let ((edge (list (l-nth args 0) (l-nth args 1))))
              (if (axr-edge-member edge out)
                  (axr-base-loop (cdr cur) out)
                  (axr-base-loop (cdr cur) (axr-append out (list edge)))))
            (axr-base-loop (cdr cur) out)))))

(define-function axr-base-proofs (edges acc)
  (if (not (pair? edges)) acc
      (axr-base-proofs (cdr edges) (cons (list 'base (car edges)) acc))))
(define-function axr-rev-proofs (xs acc)
  (if (not (pair? xs)) acc (axr-rev-proofs (cdr xs) (cons (car xs) acc))))
(define-function axr-entities-loop (edges acc)
  (if (not (pair? edges)) acc
      (let* ((e (car edges)) (x (car e)) (y (car (cdr e)))
             (a (if (axr-member x acc) acc (axr-append acc (list x)))))
        (axr-entities-loop (cdr edges) (if (axr-member y a) a (axr-append a (list y)))))))

(define-function axr-closure (base trans sym reflex)
  (let ((edges base)
        (proofs (axr-rev-proofs (axr-base-proofs base ()) ()))
        (changed 1))
    (while (= changed 1)
      (set changed 0)
      (if (= reflex 1)
          (let ((cur (axr-entities-loop base ())))
            (while (pair? cur)
              (let ((e (list (car cur) (car cur))))
                (if (not (axr-edge-member e edges))
                    (let ()
                      (set edges (axr-append edges (list e)))
                      (set proofs (axr-append proofs (list (list 'reflex e (car cur)))))
                      (set changed 1))))
              (set cur (cdr cur)))))
      (if (= sym 1)
          (let ((cur edges))
            (while (pair? cur)
              (let* ((e (car cur)) (r (list (car (cdr e)) (car e))))
                (if (not (axr-edge-member r edges))
                    (let ()
                      (set edges (axr-append edges (list r)))
                      (set proofs (axr-append proofs (list (list 'sym r e))))
                      (set changed 1))))
              (set cur (cdr cur)))))
      (if (= trans 1)
          (let ((c1 edges))
            (while (pair? c1)
              (let* ((e1 (car c1))
                     (x (car e1))
                     (y (car (cdr e1)))
                     (c2 edges))
                (while (pair? c2)
                  (let* ((e2 (car c2))
                         (a (car e2))
                         (b (car (cdr e2))))
                    (if (and (equal y a)
                             (not (axr-edge-member (list x b) edges)))
                        (let ()
                          (set edges (axr-append edges (list (list x b))))
                          (set proofs
                               (axr-append proofs
                                 (list (list 'trans (list x b) e1 e2))))
                          (set changed 1))))
                  (set c2 (cdr c2))))
              (set c1 (cdr c1))))))
    (list edges proofs)))

(define-function axr-proof-check (base proofs)
  (let ((seen base) (cur proofs) (ok true))
    (while (pair? cur)
      (let* ((st (car cur)) (tag (car st)))
        (cond
          ((equal tag 'base) ())
          ((equal tag 'sym)
           (let* ((r (l-nth st 1)) (e (l-nth st 2)))
             (if (and (axr-edge-member e seen)
                      (equal r (list (car (cdr e)) (car e))))
                 (if (not (axr-edge-member r seen))
                     (set seen (axr-append seen (list r))))
                 (set ok false))))
          ((equal tag 'trans)
           (let* ((con (l-nth st 1)) (e1 (l-nth st 2)) (e2 (l-nth st 3)))
             (if (and (axr-edge-member e1 seen) (axr-edge-member e2 seen)
                      (equal (car (cdr e1)) (car e2))
                      (equal (car con) (car e1)) (equal (car (cdr con)) (car (cdr e2))))
                 (if (not (axr-edge-member con seen))
                     (set seen (axr-append seen (list con))))
                 (set ok false))))
          ((equal tag 'reflex)
           (let* ((e (l-nth st 1)) (x (l-nth st 2)))
             (if (equal e (list x x))
                 (if (not (axr-edge-member e seen))
                     (set seen (axr-append seen (list e))))
                 (set ok false))))
          (else (set ok false))))
      (set cur (cdr cur)))
    ok))

(define-function axr-any-neg-hit (edges negs)
  (if (not (pair? negs)) false
      (if (axr-edge-member (car negs) edges) true (axr-any-neg-hit edges (cdr negs)))))
(define-function axr-missing-pos (edges pos)
  (if (not (pair? pos)) false
      (if (axr-edge-member (car pos) edges) (axr-missing-pos edges (cdr pos)) true)))

(define-function axr-record (theory)
  (let* ((id (l-nth theory 0)) (trans (l-nth theory 1)) (sym (l-nth theory 2))
         (reflex (l-nth theory 3)) (rules (l-nth theory 4))
         (cl (axr-closure pv-axr-base trans sym reflex))
         (edges (car cl)) (proofs (car (cdr cl)))
         (proof-ok (axr-proof-check pv-axr-base proofs))
         (neghit (axr-any-neg-hit edges pv-axr-neg))
         (posmiss (axr-missing-pos edges pv-axr-pos))
         (feasible (and proof-ok (not neghit) (not posmiss))))
    (list id feasible (axr-len edges) (- (axr-len edges) (axr-len pv-axr-base))
          rules proof-ok posmiss neghit edges proofs)))

(define-function axr-all-records (theories acc)
  (if (not (pair? theories)) (axr-rev-proofs acc ())
      (axr-all-records (cdr theories) (cons (axr-record (car theories)) acc))))

(define-function axr-record-flat (r)
  (list (l-nth r 0) (if (l-nth r 1) 1 0) (l-nth r 2) (l-nth r 3)
        (l-nth r 4) (if (l-nth r 5) 'ok 'bad)
        (if (l-nth r 6) 1 0) (if (l-nth r 7) 1 0)))

(define-function axr-flat-all (recs acc)
  (if (not (pair? recs)) acc
      (axr-flat-all (cdr recs) (axr-append acc (axr-record-flat (car recs))))))

(define-function axr-feasible-ids (recs acc)
  (if (not (pair? recs)) (axr-rev-proofs acc ())
      (axr-feasible-ids (cdr recs)
        (if (l-nth (car recs) 1) (cons (l-nth (car recs) 0) acc) acc))))

(define-function axr-status-line ()
  (let* ((recs (axr-all-records *AXR-THEORIES* ()))
         (feas (axr-feasible-ids recs ())))
    (list 'axstatus 'feas (axr-len feas)
          'underdet (if (> (axr-len feas) 1) true ())
          'rev pv-axr-revisions)))

(define-function axr-count-new-infeasible (old new n)
  (if (not (pair? old)) n
      (if (axr-member (car old) new)
          (axr-count-new-infeasible (cdr old) new n)
          (axr-count-new-infeasible (cdr old) new (+ n 1)))))
(define-function axr-revise ()
  (let* ((recs (axr-all-records *AXR-THEORIES* ()))
         (feas (axr-feasible-ids recs ()))
         (delta (axr-count-new-infeasible pv-axr-last-feas feas 0)))
    (set pv-axr-revisions (+ pv-axr-revisions delta))
    (set pv-axr-last-feas feas)
    (axr-status-line)))

(define-function axr-reset ()
  (set pv-axr-base (axr-base-loop GEO-FACTS ()))
  (set pv-axr-neg ()) (set pv-axr-pos ()) (set pv-axr-revisions 0)
  (let ((feas (axr-feasible-ids (axr-all-records *AXR-THEORIES* ()) ())))
    (set pv-axr-last-feas feas)
    (axr-status-line)))

(define-function axr-eval-cmd ()
  (let ((recs (axr-all-records *AXR-THEORIES* ())))
    (axr-append (list 'axeval) (axr-flat-all recs ()))))

(define-function axr-close-status ()
  (let* ((recs (axr-all-records *AXR-THEORIES* ()))
         (feas (axr-feasible-ids recs ())))
    (list 'axstatus 'feas (axr-len feas)
          'underdet (if (> (axr-len feas) 1) true ())
          'rev pv-axr-revisions)))

(define pv-axr-loaded-graph ())

(define-function axr-theory-by-id (tid cur)
  (if (not (pair? cur)) ()
      (if (equal (l-nth (car cur) 0) tid) (car cur)
          (axr-theory-by-id tid (cdr cur)))))

(define-function axr-edge-less? (a b)
  (let ((c (string-compare (car a) (car b))))
    (if (< c 0) true
        (if (> c 0) false
            (< (string-compare (car (cdr a)) (car (cdr b))) 0)))))
(define-function axr-edge-insert (e sorted)
  (if (not (pair? sorted)) (list e)
      (if (axr-edge-less? e (car sorted))
          (cons e sorted)
          (cons (car sorted) (axr-edge-insert e (cdr sorted))))))
(define-function axr-edge-sort (cur sorted)
  (if (not (pair? cur)) sorted
      (axr-edge-sort (cdr cur) (axr-edge-insert (car cur) sorted))))

(define-function axr-val-key (x)
  (cond
    ((pair? x) (concat-strings "(" (axr-list-key x) ")"))
    ((equal x ()) "()")
    ((string? x) (concat-strings "s" (number->string (string-length x)) ":" x ";"))
    ((symbol? x) (concat-strings "y" (symbol->string x) ";"))
    (else (concat-strings "n" (number->string x) ";"))))
(define-function axr-list-key (xs)
  (if (not (pair? xs)) ""
      (concat-strings (axr-val-key (car xs)) (axr-list-key (cdr xs)))))

(define-function axr-graph-hash (edges proofs)
  (let* ((se (axr-edge-sort edges ()))
         (ec (axr-list-key se))
         (pc (axr-list-key proofs)))
    (bc-fnv1a (concat-strings "G|" ec "|P|" pc))))

(define-function axr-save-graph (tid path)
  (let* ((th (axr-theory-by-id tid *AXR-THEORIES*))
         (rec (if (pair? th) (axr-record th) ())))
    (if (not (pair? th))
        (list 'axsavegraph 'fail 'unknown-theory)
        (if (not (l-nth rec 1))
            (list 'axsavegraph 'fail 'infeasible)
            (let* ((edges (l-nth rec 8)) (proofs (l-nth rec 9))
                   (hash (axr-graph-hash edges proofs))
                   (snap (list 'axgraph 1 tid
                               (axr-len edges) (axr-len proofs)
                               hash edges proofs)))
              (let ((fd (file-open path "w")))
                (wstr "(set pv-axr-loaded-graph " fd 0)
                (ax-write-val snap fd)
                (wstr ")\n" fd 0)
                (file-close fd))
              (list 'axsavegraph 'ok tid
                    'edges (axr-len edges) 'proofs (axr-len proofs)
                    'hash hash 'path path))))))

(define-function axr-load-graph (path)
  (do
    (set pv-axr-loaded-graph ())
    (load path)
    (let ((snap pv-axr-loaded-graph))
      (if (or (not (pair? snap)) (not (equal (car snap) 'axgraph)))
          (list 'axload 'fail 'format)
          (let* ((version (l-nth snap 1))
                 (tid (l-nth snap 2))
                 (ec (l-nth snap 3))
                 (pc (l-nth snap 4))
                 (sh (l-nth snap 5))
                 (edges (l-nth snap 6))
                 (proofs (l-nth snap 7))
                 (th (axr-theory-by-id tid *AXR-THEORIES*)))
            (cond
              ((not (equal version 1)) (list 'axload 'fail 'version))
              ((not (pair? th)) (list 'axload 'fail 'unknown-theory))
              ((not (pair? edges)) (list 'axload 'fail 'format-edges))
              ((not (pair? proofs)) (list 'axload 'fail 'format-proofs))
              ((not (= ec (axr-len edges))) (list 'axload 'fail 'edge-count))
              ((not (= pc (axr-len proofs))) (list 'axload 'fail 'proof-count))
              ((not (axr-proof-check pv-axr-base proofs)) (list 'axload 'fail 'proof))
              ((not (= sh (axr-graph-hash edges proofs))) (list 'axload 'fail 'hash))
              ((not (= sh (let* ((r (axr-record th)))
                            (axr-graph-hash (l-nth r 8) (l-nth r 9)))))
               (list 'axload 'fail 'closure-hash))
              (else
               (list 'axload 'ok tid 'edges (axr-len edges)
                     'proofs (axr-len proofs) 'hash sh))))))))

(define-function axr-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":axreset") (axr-reset))
      ((equal c ":axeval") (axr-eval-cmd))
      ((equal c ":axstatus") (axr-close-status))
      ((equal c ":axneg")
       (if (< (l-len toks) 3) (list 'error 'usage ":axneg A B")
           (do
             (set pv-axr-neg
                  (axr-append pv-axr-neg
                    (list (list (l-nth toks 1) (l-nth toks 2)))))
             (axr-revise))))
      ((equal c ":axpos")
       (if (< (l-len toks) 3) (list 'error 'usage ":axpos A B")
           (do
             (set pv-axr-pos
                  (axr-append pv-axr-pos
                    (list (list (l-nth toks 1) (l-nth toks 2)))))
             (axr-revise))))
      ((equal c ":axsavegraph")
       (if (< (l-len toks) 3) (list 'error 'usage ":axsavegraph TID PATH")
           (axr-save-graph (string->symbol (l-nth toks 1)) (l-nth toks 2))))
      ((equal c ":axloadgraph")
       (if (< (l-len toks) 2) (list 'error 'usage ":axloadgraph PATH")
           (axr-load-graph (l-nth toks 1))))
      (else (list 'unknown c)))))

(define-function axr-write-state (fd)
  (wstr "(set pv-axr-revisions " fd 0) (wstr (number->string pv-axr-revisions) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-axr-neg " fd 0) (ax-write-val pv-axr-neg fd) (wstr ")\n" fd 0)
  (wstr "(set pv-axr-pos " fd 0) (ax-write-val pv-axr-pos fd) (wstr ")\n" fd 0)
  (wstr "(set pv-axr-last-feas " fd 0) (ax-write-val pv-axr-last-feas fd) (wstr ")\n" fd 0)
  'ok)
(define-function axr-reset-state ()
  (set pv-axr-base ()) (set pv-axr-neg ()) (set pv-axr-pos ())
  (set pv-axr-revisions 0) (set pv-axr-last-feas ()))

(set *extra-save-hook* (l-append *extra-save-hook* (list (lambda (fd) (axr-write-state fd)))))
(set *extra-load-reset* (l-append *extra-load-reset* (list (lambda () (axr-reset-state)))))
(set *extra-after-load* (l-append *extra-after-load* (list (lambda () (set pv-axr-base (axr-base-loop GEO-FACTS ()))))))
(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (axr-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *axr-prev-repl-hook*) ((car *axr-prev-repl-hook*) toks) r)
          r)))))

;; initialize base facts from GE0 corpus loaded before this module
(set pv-axr-base (axr-base-loop GEO-FACTS ()))
