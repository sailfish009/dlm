;;; 0509: 원시 정수 특징 + matrix(6x5) 정수 선형 가중치.
;;; 학습 신호 = 커널 admit-rule 판정뿐(accept +feat, reject -feat).
;;; 4-arm: 정적 / 혼합전역(pooled) / 0508 수동 버킷 / 0509 선형.
;;; 평가: ID(4노드 3가족) + 크기 OOD(3노드/5노드) + 잡음 OOD(별+2홉 간선 1개).

(define-function cell-rule (idx)
  (let* ((x (list 'var (string->symbol (concat-strings "x" (number->string idx)))))
         (y (list 'var (string->symbol (concat-strings "y" (number->string idx)))))
         (z (list 'var (string->symbol (concat-strings "z" (number->string idx)))))
         (P (l-atom 'parent (list x y)))
         (Q (l-atom 'parent (list y z)))
         (PXZ (l-atom 'parent (list x z)))
         (PZY (l-atom 'parent (list z y)))
         (PYX (l-atom 'parent (list y x)))
         (PYZ (l-atom 'parent (list y z)))
         (G (l-atom 'grandparent (list x z)))
         (S (l-atom 'sib (list x z)))
         (C (l-atom 'child (list x z))))
    (cond
      ((= idx 0) (l-rule G (list PXZ)))
      ((= idx 1) (l-rule G (list P PXZ)))
      ((= idx 2) (l-rule G (list P PZY)))
      ((= idx 3) (l-rule S (list PYX PYZ)))
      ((= idx 4) (l-rule C (list (l-atom 'parent (list z x)))))
      (true (l-rule G (list P Q))))))

(define-function chain-pairs (ns acc)
  (if (not (pair? (cdr ns))) acc
      (chain-pairs (cdr ns) (l-append acc (list (list (car ns) (car (cdr ns))))))))
(define-function star-pairs (ns)
  (if (not (pair? (cdr ns))) () (l-map (lambda (m) (list (car ns) m)) (cdr ns))))
(define-function rev-pairs (ns)
  (if (not (pair? (cdr ns))) () (l-map (lambda (m) (list m (car ns))) (cdr ns))))
(define-function all-pairs* (all ns pred acc)
  (if (not (pair? ns)) acc
      (all-pairs* all (cdr ns) pred
        (l-append acc (l-map (lambda (m) (l-atom pred (list (car ns) m))) all)))))
(define-function all-pairs (ns pred acc) (all-pairs* ns ns pred acc))
(define-function allowed-gp (ns acc)
  (if (not (pair? (cdr (cdr ns)))) acc
      (allowed-gp (cdr ns) (l-append acc (list (l-atom 'grandparent (list (car ns) (car (cdr (cdr ns))))))))))
(define-function without (as bs) (l-filter (lambda (a) (not (l-member? a bs))) as))

;;; 잡음 OOD: 별 그래프 + 2-홉 간선 1개 추가 (별 과제와 같은 허용 술어)
(define-function noise-pairs (ns)
  (l-append (star-pairs ns) (list (list (car (cdr ns)) (car (cdr (cdr ns)))))))

(define-function ktask (ns fam)
  (set pv-pairs (cond ((equal fam 'chain) (chain-pairs ns ()))
                      ((equal fam 'star) (star-pairs ns))
                      ((equal fam 'noise) (noise-pairs ns))
                      (true (rev-pairs ns))))
  (set pv-prohibited
    (l-append
      (l-append
        (without (all-pairs ns 'grandparent ()) (if (equal fam 'chain) (allowed-gp ns ()) ()))
        (without (all-pairs ns 'sib ())
                 (if (or (equal fam 'star) (equal fam 'noise)) (all-pairs (cdr ns) 'sib ()) ())))
      (without (all-pairs ns 'child ())
               (if (equal fam 'revstar) (l-map (lambda (m) (l-atom 'child (list (car ns) m))) (cdr ns)) ()))))
  (set pv-sfacts ()) (set pv-srules ()) (set pv-rules (list pv-base pv-rec))
  (set pv-warrant ()) (set pv-withdrawn ()) (set pv-sguards ()) (rebuild))


(define CELLS (list 0 1 2 3 4 5))

;;; ---------- 원시 정수 특징 ----------
(define-function cnt-car (x ps) (let ((n 0)) (list-do p ps (if (equal (car p) x) (set n (+ n 1)))) n))
(define-function cnt-cadr (x ps) (let ((n 0)) (list-do p ps (if (equal (car (cdr p)) x) (set n (+ n 1)))) n))
(define-function add-distinct (xs acc)
  (if (not (pair? xs)) acc
      (add-distinct (cdr xs) (if (l-member? (car xs) acc) acc (l-append acc (list (car xs)))))))
(define-function pair-nodes (ps acc)
  (if (not (pair? ps)) acc
      (pair-nodes (cdr ps) (add-distinct (list (car (car ps)) (car (cdr (car ps)))) acc))))
(define-function max-over (f xs m)
  (if (not (pair? xs)) m (let ((v (f (car xs)))) (max-over f (cdr xs) (if (> v m) v m)))))
(define-function count-2hop (ps)
  (let ((n 0))
    (list-do p1 ps (list-do p2 ps (if (equal (car (cdr p1)) (car p2)) (set n (+ n 1)))))
    n))
;;; 특징 벡터 (1, n-2hop, max-out, max-in, n-edges)
(define-function feat-vec (ps)
  (list 1 (count-2hop ps)
        (max-over (lambda (x) (cnt-car x ps)) (pair-nodes ps ()) 0)
        (max-over (lambda (y) (cnt-cadr y ps)) (pair-nodes ps ()) 0)
        (l-len ps)))

;;; ---------- 선형 가중치 행렬 6x5 ----------
(define-function dot (ws fs) (let ((s 0) (c ws) (f fs))
  (while (and (pair? c) (pair? f)) (set s (+ s (* (car c) (car f)))) (set c (cdr c)) (set f (cdr f))) s))
(define-function row-of (m i)
  (let ((j 0) (c (mx-c m)) (out ()))
    (while (< j c) (set out (l-append out (list (mx-at m i j)))) (set j (+ j 1)))
    out))
(define-function row-add! (m i fs k)
  (let ((j 0) (c (mx-c m)))
    (while (< j c) (mx-set m i j (+ (mx-at m i j) (* k (l-nth fs j)))) (set j (+ j 1)))
    m))
(define W (mx-new 6 5 0))

(define-function verdict-of (ns fam idx)
  (ktask ns fam)
  (let ((r (admit-rule (cell-rule idx))))
    (if (equal (car r) 'accept) true false)))

(define-function ktask-pairs (ns fam)
  (ktask ns fam)
  pv-pairs)

;;; 학습: 판정 accept -> +feat, reject -> -feat
(define-function train-task (ns fam)
  (let ((fv (feat-vec (ktask-pairs ns fam))))
    (list-do idx CELLS
      (row-add! W idx fv (if (verdict-of ns fam idx) 1 -1)))
    fv))

(define TR_CHAIN (list (list "a" "b" "c" "d") (list "e" "f" "g" "h")
                      (list "i" "j" "k" "l") (list "m" "n" "o" "p")))
(define TR_STAR (list (list "s1" "a1" "a2" "a3") (list "s2" "b1" "b2" "b3")
                     (list "s3" "d1" "d2" "d3") (list "s4" "e1" "e2" "e3")))
(define TR_REV (list (list "v1" "A1" "A2" "A3") (list "v2" "B1" "B2" "B3")
                    (list "v3" "D1" "D2" "D3") (list "v4" "E1" "E2" "E3")))
(define-function train-all (ts fam) (list-do t ts (train-task t fam)) (l-len ts))
(emit "L-TRAIN" (list (train-all TR_CHAIN 'chain) (train-all TR_STAR 'star) (train-all TR_REV 'revstar)))
(emit "L-W" (l-map (lambda (i) (row-of W i)) CELLS))

;;; ---------- 4-arm 평가 ----------
(define POOLED (list 3 4 5 0 1 2))
(define-function attempts (ns fam ord)
  (let ((n 0) (hit 0) (cur ord))
    (while (and (pair? cur) (= hit 0))
      (set n (+ n 1))
      (ktask ns fam)
      (if (equal (car (admit-rule (cell-rule (car cur)))) 'accept) (set hit 1))
      (set cur (cdr cur)))
    n))
(define-function pair-node-list (ps) (pair-nodes ps ()))

;;; 0508 수동 버킷 (기준선)
(define-function bucket-feat (ps)
  (if (> (count-2hop ps) 0) "chain"
      (if (>= (max-over (lambda (x) (cnt-car x ps)) (pair-node-list ps) 0) 3) "starout"
          (if (>= (max-over (lambda (y) (cnt-cadr y ps)) (pair-node-list ps) 0) 3) "starin" "other"))))
(define BUCKET-ORDERS
  (list (list "chain" (list 5 0 1 2 3 4)) (list "starout" (list 3 0 1 2 4 5))
        (list "starin" (list 4 0 1 2 3 5))))
(define-function bucket-order (ns fam)
  (let* ((_ (ktask ns fam)) (f (bucket-feat pv-pairs)) (h (l-assoc f BUCKET-ORDERS)))
    (if (pair? h) (car (cdr h)) CELLS)))
;;; 0509 선형
(define-function pick-best-lin (cs best bestsc fv)
  (if (not (pair? cs)) best
      (let ((sc (dot (row-of W (car cs)) fv)))
        (if (or (> sc bestsc) (and (= sc bestsc) (< (car cs) best)))
            (pick-best-lin (cdr cs) (car cs) sc fv)
            (pick-best-lin (cdr cs) best bestsc fv)))))
(define-function sort-lin (cs fv acc)
  (if (not (pair? cs)) acc
      (let ((b (pick-best-lin cs 999 -999999 fv)))
        (sort-lin (l-filter (lambda (c) (not (equal c b))) cs) fv (l-append acc (list b))))))
(define-function lin-order (ns fam)
  (ktask ns fam)
  (sort-lin CELLS (feat-vec pv-pairs) ()))

(define-function arm-total (tasks which)
  (let ((s 0))
    (list-do p tasks
      (let* ((ns (car p)) (fam (car (cdr p)))
             (ord (cond ((equal which 'static) CELLS)
                        ((equal which 'pooled) POOLED)
                        ((equal which 'bucket) (bucket-order ns fam))
                        (true (lin-order ns fam)))))
        (set s (+ s (attempts ns fam ord)))))
    s))
(define-function all-arms (tasks)
  (list (arm-total tasks 'static) (arm-total tasks 'pooled)
        (arm-total tasks 'bucket) (arm-total tasks 'linear)))

(define TASK-ID
  (list (list (list "q1" "q2" "q3" "q4") 'chain) (list (list "r1" "r2" "r3" "r4") 'chain)
        (list (list "p1" "m1" "m2" "m3") 'star) (list (list "p2" "n1" "n2" "n3") 'star)
        (list (list "z1" "k1" "k2" "k3") 'revstar) (list (list "z2" "l1" "l2" "l3") 'revstar)))
(define TASK-SIZE
  (list (list (list "sp" "x1" "x2") 'star)
        (list (list "sr" "y1" "y2") 'revstar)
        (list (list "c1" "c2" "c3" "c4" "c5") 'chain)
        (list (list "sx" "w1" "w2" "w3" "w4") 'star)))
(define TASK-NOISE
  (list (list (list "np" "u1" "u2" "u3") 'noise)
        (list (list "nq" "t1" "t2" "t3") 'noise)))
(emit "L-ID" (all-arms TASK-ID))
(emit "L-SIZE" (all-arms TASK-SIZE))
(emit "L-NOISE" (all-arms TASK-NOISE))
(emit "L-SIZE-FEATS" (l-map (lambda (p) (let ((_ (ktask (car p) (car (cdr p))))) (feat-vec pv-pairs))) TASK-SIZE))
