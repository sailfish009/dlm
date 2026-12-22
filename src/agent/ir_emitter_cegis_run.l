;;; dlm 0.0609 — non-circular native CEGIS driver.
(define IRN-TYPES ())
(load "src/dlm/ir_native.l")
(load "src/dlm/ir_native_lex.l")
(load "src/dlm/ir_native_ll.l")
(load "src/dlm/ir_undef_theory.l")
(load "src/dlm/ir_undef_oracle.l")
(load "src/dlm/ir_emitter_model.l")
(load "src/dlm/ir_emitter_cegis.l")

(em-extract-emitters "/research/maru_v0.0019/src/maru/source/compiler/emit-llvm.l")
(em-scan-ll "/research/maru_v0.0019/runtime/maru-socket.ll")
(cg-run-all)
