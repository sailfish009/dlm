;;; dlm v0.0901 (neurosym v0.0214) — native Maru Lean certificate bridge.
;;; Invokes pinned Lean via Maru run-program, writes stdout/stderr iteratively,
;;; and returns a compact status requiring S1_LEAN_CERT_OK and rejecting bad axioms.
(define-function s1-lean-run (cert logp)
  (let* ((out (begin
                (run-program
                  "/research/toolchain/lean-4.28.0-linux/bin/lean"
                  (list cert) () () 'string ())))
         (txt (if (string? out) out "")))
    (es-write-file logp txt)
    (let* ((has-ok (u-contains? txt "S1_LEAN_CERT_OK"))
           (has-ax (u-contains? txt "depends on axioms"))
           (bad (or
                  (u-contains? txt "sorryAx")
                  (u-contains? txt "sorry")
                  (u-contains? txt "Lean.ofReduceBool")
                  (u-contains? txt "trustCompiler")
                  (u-contains? txt "error:")))
           (ok (and has-ok (not bad))))
      (list 's1lean
        (concat-strings
          (if ok "ok" "fail")
          "|lean_ok=" (if has-ok "1" "0")
          "|axioms=" (if has-ax "1" "0")
          "|bad=" (if bad "1" "0")
          "|bytes=" (number->string (string-length txt)))))))
(defcmd ":s1lean" (args)
  (let* ((cert (car args))
         (logp (cadr args)))
    (s1-lean-run cert logp)))
