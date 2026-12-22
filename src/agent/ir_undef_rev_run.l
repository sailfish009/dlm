(define IRN-TYPES ())
;;; dlm 0.0596 — native revision-loop driver for undef constraint theories
(load "src/dlm/ir_native.l")
(load "src/dlm/ir_undef_theory.l")
(load "out/ir_undef_oracle.l")
(load "src/dlm/ir_undef_rev.l")
(irur-reset)
(emit "IRUR-BASE" (list 'irurbase 'feasible (irur-feasible-len)
                        'selected pv-irur-selected
                        'underdet (if (> (irur-feasible-len) 1) "true" "false")))
(irur-stream-cases IRUR-CASES)
(let* ((tid pv-irur-selected)
       (s6 (irur-sem-metric "v0006" tid))
       (s15 (irur-sem-metric "v0015" tid))
       (a6 (irur-accept-metric "v0006" tid))
       (a15 (irur-accept-metric "v0015" tid))
       (e6 (irur-exact-for tid "v0006"))
       (e15 (irur-exact-for tid "v0015")))
  (emit "IRUR-FINAL"
        (list 'irurfinal 'selected tid
              'feasible (irur-feasible-len)
              'revisions pv-irur-revisions
              'retractions pv-irur-retractions
              'steps pv-irur-steps
              'underdet (if (> (irur-feasible-len) 1) "true" "false")
              'sem_v0006 (l-nth s6 0) (l-nth s6 1)
              'sem_v0015 (l-nth s15 0) (l-nth s15 1)
              'accept_v0006 (l-nth a6 0) (l-nth a6 1)
              'accept_v0015 (l-nth a15 0) (l-nth a15 1)
              'exact_v0006 e6 'exact_v0015 e15)))
