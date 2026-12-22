;;; dlm 0.0584 — native Maru Lisp repair operator equivalence driver
(load "out/native_repair_cases.l")
(load "src/dlm/ir_native.l")
(define-function irn-run (cases br-total br-ok undef-total undef-ok ret-total ret-ok phi-total phi-ok mismatch)
  (if (not (pair? cases))
      (list 'irnative 'ok
            'br br-ok 'br_total br-total
            'undef undef-ok 'undef_total undef-total
            'ret ret-ok 'ret_total ret-total
            'phi phi-ok 'phi_total phi-total
            'mismatch mismatch)
      (let* ((c (car cases)) (cls (l-nth c 0)) (name (l-nth c 1))
             (broken (l-nth c 2)) (expected (l-nth c 3))
             (got (irn-repair-case cls broken)))
        (let ((same (equal got expected)))
          (if (equal cls "br")
              (irn-run (cdr cases) (+ br-total 1) (if same (+ br-ok 1) br-ok)
                       undef-total undef-ok ret-total ret-ok phi-total phi-ok
                       (if same mismatch (+ mismatch 1)))
              (if (equal cls "undef")
                  (irn-run (cdr cases) br-total br-ok
                           (+ undef-total 1) (if same (+ undef-ok 1) undef-ok)
                           ret-total ret-ok phi-total phi-ok
                           (if same mismatch (+ mismatch 1)))
                  (if (equal cls "ret")
                      (irn-run (cdr cases) br-total br-ok undef-total undef-ok
                               (+ ret-total 1) (if same (+ ret-ok 1) ret-ok)
                               phi-total phi-ok
                               (if same mismatch (+ mismatch 1)))
                      (irn-run (cdr cases) br-total br-ok undef-total undef-ok
                               ret-total ret-ok
                               (+ phi-total 1) (if same (+ phi-ok 1) phi-ok)
                               (if same mismatch (+ mismatch 1))))))))))
(emit "IRNATIVE" (irn-run IRN-CASES 0 0 0 0 0 0 0 0 0))
