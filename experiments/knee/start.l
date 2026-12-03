;;; knee 단계 측정 실행부 (0.0293): stage 0=load, 1=+close, 2=+query, 3=+edit.
;;; Maru 에 시계가 없으므로 단계별 프로세스 시간 차이로 분해한다.
(define *kc* ())
(define *kc-n* 0)
(define *qres* ())
(define *w0* 0)
(define *edb* ())
(n-reset)
(if (>= *kn-stage* 1)
  (begin
    (set *steps* 0) (set *exhausted* false) (set *budget* 2000000)
    (set *kc* (l-close *kn-facts* (l-map dr-rule *kn-rules*) 2000000))
    (set *kc-n* (l-len (l-nth *kc* 1)))
    (print "BUILD atoms=" *kc-n* " steps=" (l-nth *kc* 2)
           " unify=" *n-unify* " look=" *n-look* " append=" *n-append* "\n")))
(if (>= *kn-stage* 2)
  (begin
    (n-reset)
    (define *q* 0)
    (list-do a *kn-queries*
      (set *q* (+ *q* (if (l-lookup a (l-nth *kc* 1)) 1 0))))
    (print "QUERY n=" (l-len *kn-queries*) " hits=" *q* " scans=" *n-scan* "\n")))
(if (>= *kn-stage* 3)
  (begin
    (define *pp* 0)
    (list-do a *kn-queries* (set *pp* (+ *pp* (l-nth (p-prove (l-nth *kc* 1) (l-map dr-rule *kn-rules*) a 2000000) 3))))
    (print "PROOF n=" (l-len *kn-queries*) " probes=" *pp* "\n")))
(if (>= *kn-stage* 4)
  (begin
    (set *edb* (l-map l-fact-atom *kn-facts*))
    (dr-seed *edb* *kn-rules* (l-nth *kc* 1))
    (set *w0* *dr-work*)
    (dr-add-fact (l-atom 'p0 (list "x0_0_0" "x0_1_5")))
    (print "EDIT inc=" (- *dr-work* *w0*) " atoms_before=" *kc-n*
           " atoms_after=" (l-len (dr-atom-set *dr-facts*)) "\n")))
(print "END\n")
