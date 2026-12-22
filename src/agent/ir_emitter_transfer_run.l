;;; dlm 0.0610 — held-out transfer driver for frozen emitter model rules.
(define IRN-TYPES ())
(load "src/dlm/ir_native.l")
(load "src/dlm/ir_native_lex.l")
(load "src/dlm/ir_native_ll.l")
(load "src/dlm/ir_undef_theory.l")
(load "src/dlm/ir_undef_oracle.l")
(load "src/dlm/ir_emitter_model.l")
(load "src/dlm/ir_emitter_cegis.l")
(load "src/dlm/ir_emitter_transfer.l")

(xf-run (xf-getenv "XFER_TAG") (xf-getenv "XFER_PATH"))
