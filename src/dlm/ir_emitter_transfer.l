;;; dlm 0.0610 — frozen 0.0609 causal-model / CEGIS rule transfer evaluation.
;;; Loads the frozen model and applies the four synthesized premises to held-out
;;; runtime IR without re-learning, validating every match with the actual
;;; rewrite oracle.

(define-function xf-getenv (name)
  (uro-trim
   (run-program "/bin/sh"
                (list "-c" (concat-strings "printf %s \"$" name "\""))
                0 () 'string ())))

(define-function xf-rule-stats (insts op constraints)
  (let ((cur insts) (n 0) (bad 0))
    (while (pair? cur)
      (let ((inst (car cur)))
        (if (cg-matches inst constraints)
            (do
              (set n (+ n 1))
              (if (not (cg-oracle-valid? op inst)) (set bad (+ bad 1))))))
      (set cur (cdr cur)))
    (list n bad)))

(define-function xf-match-count (insts constraints)
  (let ((cur insts) (n 0))
    (while (pair? cur)
      (if (cg-matches (car cur) constraints) (set n (+ n 1)))
      (set cur (cdr cur)))
    n))

(define-function xf-match-any (insts c1 c2 c3)
  (let ((cur insts) (n 0))
    (while (pair? cur)
      (let ((inst (car cur)))
        (if (or (cg-matches inst c1) (cg-matches inst c2) (cg-matches inst c3))
            (set n (+ n 1))))
      (set cur (cdr cur)))
    n))

(define-function xf-oracle-count (insts op)
  (let ((cur insts) (n 0))
    (while (pair? cur)
      (if (cg-oracle-valid? op (car cur)) (set n (+ n 1)))
      (set cur (cdr cur)))
    n))

(define-function sub1 (n) (if (> n 0) (- n 1) 0))

(define-function xf-run (tag path)
  (em-extract-emitters "/research/maru_v0.0019/src/maru/source/compiler/emit-llvm.l")
  (em-scan-ll path)
  (set *CG-CACHE* (cg-cache-init))
  (let* ((lit-real (cg-lit-list-insts (irn-rev *EM-LIT-RECS* ())))
         (pair-real (cg-list-insts (irn-rev *EM-PAIR-RECS* ())))
         (c1 (list (cons "cons" "NONE")))
         (c2 (list (cons "width_ok" "1")))
         (c3 (list (cons "small" "1") (cons "width_ok" "0")
                   (cons "dsttype" "%word")))
         (c4 (list (cons "width_ok" "1") (cons "oop_uses" "2")))
         (s1 (xf-rule-stats lit-real "O1_DROP_LITERAL" c1))
         (s2 (xf-rule-stats pair-real "O2_PAIR_SUBST" c2))
         (s3 (xf-rule-stats pair-real "O3_PAIR_ZEXT" c3))
         (s4 (xf-rule-stats pair-real "O4_PAIR_DROP" c4))
         (o1v (xf-oracle-count lit-real "O1_DROP_LITERAL"))
         (o2v (xf-oracle-count pair-real "O2_PAIR_SUBST"))
         (o3v (xf-oracle-count pair-real "O3_PAIR_ZEXT"))
         (o4v (xf-oracle-count pair-real "O4_PAIR_DROP"))
         (union (xf-match-any pair-real c2 c3 c4)))
    (emit "TRANSFER"
          (list 'transferase
                'tag tag
                'functions *EM-FUNC-COUNT*
                'labels *EM-LABELS-SEEN*
                'roundtrip *EM-ROUNDTRIP*
                'dead_lit *EM-DEAD-LIT*
                'dead_all *EM-DEAD-ALL*
                'unknown *EM-UNKNOWN*
                'lit_total (irn-len lit-real)
                'pair_total (irn-len pair-real)
                'o1_match (l-nth s1 0) 'o1_bad (l-nth s1 1)
                'o2_match (l-nth s2 0) 'o2_bad (l-nth s2 1)
                'o3_match (l-nth s3 0) 'o3_bad (l-nth s3 1)
                'o4_match (l-nth s4 0) 'o4_bad (l-nth s4 1)
                'o1_valid o1v 'o2_valid o2v
                'o3_valid o3v 'o4_valid o4v
                'pair_union union
                'o1_missed (- o1v (- (l-nth s1 0) (l-nth s1 1)))
                'pair_missed (- (+ o2v o3v) (+ (- (l-nth s2 0) (l-nth s2 1))
                                             (- (l-nth s3 0) (l-nth s3 1)))))
          )))

