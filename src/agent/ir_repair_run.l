;;; driver: emit broken + candidate repaired LLVM IR for compiler-oracle benchmark
(load "src/dlm/ir_repair.l")
(define-function irp-write-variant (name stage funcs)
  (let ((path (concat-strings "out/ir_repair/" name "_" stage ".ll"))
        (st (irp-check-funcs funcs)))
    (do
      (irp-emit-fixture path funcs)
      (emit (concat-strings "CASE " name " " stage) st))))

(define-function irp-emit-case (name broken)
  (do
    (irp-write-variant name "broken" broken)
    (irp-write-variant name "fix_phi" (irp-repair broken "phi"))
    (irp-write-variant name "fix_brtype" (irp-repair broken "brtype"))
    (irp-write-variant name "fix_undef" (irp-repair broken "undef"))
    (irp-write-variant name "fix_ret" (irp-repair broken "ret"))))

(define-function irp-driver ()
  (do
    (irp-emit-fixture "out/ir_repair/valid.ll" MARU-IR-SUBSET)
    (emit "VALID" (irp-check-funcs MARU-IR-SUBSET))
    (irp-emit-case "phi_train" (irp-mutate-phi MARU-IR-SUBSET "memset" "loop" 1 "loop"))
    (irp-emit-case "phi_test" (irp-mutate-phi MARU-IR-SUBSET "strlen" "loop" 1 "entry"))
    (irp-emit-case "br_train" (irp-mutate-br-cond MARU-IR-SUBSET "memset" "loop" "%val8"))
    (irp-emit-case "br_test" (irp-mutate-br-cond MARU-IR-SUBSET "strlen" "loop" "%ch"))
    (irp-emit-case "undef_train" (irp-mutate-use MARU-IR-SUBSET "strlen" "loop" 1 3 "%missingptr"))
    (irp-emit-case "undef_test" (irp-mutate-use MARU-IR-SUBSET "memset" "entry" 0 3 "%missingptr"))
    (irp-emit-case "ret_train" (irp-mutate-missing-ret MARU-IR-SUBSET "strlen" "exit"))
    (irp-emit-case "ret_test" (irp-mutate-missing-ret MARU-IR-SUBSET "m_caar.code" "entry"))))
(irp-driver)
