;;; 규모 삭제: mode 0=build, 1=+delfact, 2=+delrule, 3=full l-close, 4=delfact+check, 5=delrule+check
(define *atoms* (l-map l-fact-atom *kn-facts*))
(if (= *d2-mode* 3)
  (begin
    (define *C3* (l-close *kn-facts* (l-map dr-rule *kn-rules*) 4000000))
    (print "FULL atoms=" (l-len (l-nth *C3* 1)) " steps=" (l-nth *C3* 2) "\n"))
  (begin
    (d2-full *atoms* *kn-rules*)
    (print "BUILD atoms=" (l-len (d2-atoms)) "\n")
    (if (or (= *d2-mode* 1) (= *d2-mode* 4))
      (begin (d2-del-edb (l-atom 'p0 (list "x0_0_0" "x0_0_1"))) (print "DELFACT atoms=" (l-len (d2-atoms)) "\n")))
    (if (or (= *d2-mode* 2) (= *d2-mode* 5))
      (begin (d2-del-rule "r0") (print "DELRULE atoms=" (l-len (d2-atoms)) "\n")))
    (if (or (= *d2-mode* 4) (= *d2-mode* 5))
      (begin
        (define *A* (d2-atoms))
        (define *C4* (l-close (dr-edb-facts *d2-edb* 0 ()) (l-map dr-rule *d2-rules*) 4000000))
        (define *B* (dr-atom-set (l-nth *C4* 1)))
        (print "SAME " (if (dr-same? *A* *B*) 1 0) "\n")))))
(print "END\n")
