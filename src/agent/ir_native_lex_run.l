;;; dlm 0.0593 — Python-free native LLVM lexer driver
(define IRN-TYPES ())
(load "src/dlm/ir_native.l")
(load "src/dlm/ir_native_lex.l")
(emit "IRLEX" (lex-file-stats "/research/maru_v0.0015/runtime/maru-socket.ll"))
