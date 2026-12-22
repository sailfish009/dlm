;;; dlm 0.0607 — native emitter extraction + residual attribution driver.
(define IRN-TYPES ())
(load "src/dlm/ir_native.l")
(load "src/dlm/ir_native_lex.l")
(load "src/dlm/ir_native_ll.l")
(load "src/dlm/ir_undef_theory.l")
(load "src/dlm/ir_undef_oracle.l")
(load "src/dlm/ir_emitter_model.l")

(define-function em-join-words (words sep)
  (let ((cur words) (out "") (first true))
    (while (pair? cur)
      (if first
          (do (set out (car cur)) (set first false))
        (set out (concat-strings out sep (car cur))))
      (set cur (cdr cur)))
    out))

(define-function em-driver-extract ()
  (let* ((src "/research/maru_v0.0019/src/maru/source/compiler/emit-llvm.l")
         (res (em-extract-emitters src))
         (emitters (car res))
         (forms (l-nth res 1))
         (cur emitters))
    (while (pair? cur)
      (let* ((e (car cur)) (name (l-nth e 0)) (kind (l-nth e 1))
             (ops (l-nth e 2)) (extra (l-nth e 3)))
        (emit "EMITTER"
              (list 'emitter 'name name 'kind kind
                    'ops (em-join-words ops ",") 'extra extra)))
      (set cur (cdr cur)))
    (emit "EMITTER-GRAPH"
          (list 'emittergraph 'unique (irn-len emitters)
                'forms forms 'dups (- forms (irn-len emitters))
                'nodes (irn-len emitters)))))

(define-function em-driver-scan ()
  (let* ((ll "/research/maru_v0.0019/runtime/maru-socket.ll")
         (nf (em-scan-ll ll))
         (cur *EM-PAIR-MAP*))
    (while (pair? cur)
      (let ((k (car (car cur))) (v (cdr (car cur))))
        (emit "EMITTER-PROV" (list 'emprov k v)))
      (set cur (cdr cur)))
    (emit "EMITTER-PROVSUM"
          (list 'emprovsum 'functions nf
                'dead_lit *EM-DEAD-LIT* 'dead_all *EM-DEAD-ALL*
                'word_const *EM-WORD-CONST* 'word_reg *EM-WORD-REG*
                'i1 *EM-I1* 'i8 *EM-I8* 'same_i8 *EM-SAME-I8*
                'roundtrip_total *EM-ROUNDTRIP*
                'bitcast *EM-BITCAST* 'indirect *EM-INDIRECT*
                'unknown *EM-UNKNOWN* 'multi_use *EM-MULTI-USE*))
    (let ((mr (irn-rev *EM-MULTI-RECS* ())))
      (while (pair? mr)
        (emit "EMITTER-MULTI" (list 'emmulti (car (car mr)) (l-nth (car mr) 1)
                                    (l-nth (car mr) 2) (l-nth (car mr) 3)))
        (set mr (cdr mr))))))

(em-driver-extract)
(em-driver-scan)
