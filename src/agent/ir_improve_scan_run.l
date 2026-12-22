;;; dlm 0.0599 — full 509-function improvement-signal scan using native parser
(define IRN-TYPES ())
(load "src/dlm/ir_native.l")
(load "src/dlm/ir_native_lex.l")
(load "src/dlm/ir_native_ll.l")
(load "src/dlm/ir_undef_theory.l")
(load "src/dlm/ir_undef_oracle.l")
(load "src/dlm/ir_native_parse.l")
(load "src/dlm/ir_improve.l")
(let* ((src "/research/maru_v0.0015/runtime/maru-socket.ll")
       (parsed (ll-parse-source src))
       (res (lp-parse-all parsed))
       (funcs (l-nth res 9))
       (cur funcs)
       (nf 0) (p2i 0) (i2p 0) (rp_p2i 0) (rp_i2p 0)
       (bc 0) (resbc 0) (ind 0) (calls 0) (asm 0)
       (frt 0) (fbc 0) (find 0) (wc 0) (wr 0) (i1c 0) (i8c 0) (oth 0))
  (while (pair? cur)
    (let ((s (imp-scan-fn (car cur))))
      (set nf (+ nf 1))
      (set p2i (+ p2i (l-nth s 0)))
      (set i2p (+ i2p (l-nth s 1)))
      (set rp_p2i (+ rp_p2i (l-nth s 2)))
      (set rp_i2p (+ rp_i2p (l-nth s 3)))
      (set bc (+ bc (l-nth s 4)))
      (set resbc (+ resbc (l-nth s 5)))
      (set ind (+ ind (l-nth s 6)))
      (set calls (+ calls (l-nth s 7)))
      (set asm (+ asm (l-nth s 8)))
      (set frt (+ frt (l-nth s 9)))
      (set fbc (+ fbc (l-nth s 10)))
      (set find (+ find (l-nth s 11)))
      (set wc (+ wc (l-nth s 12)))
      (set wr (+ wr (l-nth s 13)))
      (set i1c (+ i1c (l-nth s 14)))
      (set i8c (+ i8c (l-nth s 15)))
      (set oth (+ oth (l-nth s 16))))
    (set cur (cdr cur)))
  (emit "IMPROVE-SCAN"
        (list 'improve 'functions nf
              'ptrtoint p2i 'inttoptr i2p
              'roundtrip_ptrtoint_of_inttoptr rp_p2i
              'roundtrip_inttoptr_of_ptrtoint rp_i2p
              'roundtrip_total (+ rp_p2i rp_i2p)
              'roundtrip_funcs frt
              'bitcast bc 'residual_target_bitcast resbc
              'residual_bitcast_funcs fbc
              'indirect_call ind 'indirect_call_funcs find
              'call_total calls 'asmcall asm
              'rt_word_const wc 'rt_word_reg wr
              'rt_i1 i1c 'rt_i8 i8c 'rt_other oth)))
