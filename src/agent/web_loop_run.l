;;; G-WEB-LOOP driver: actual REPL stdin stream, then report admitted web facts.
(emit "WEB-READY" (dlm 'status))
(emit "WEB-OUT" (dlm 'repl))
(define-function web-emit-atoms (cur)
  (if (not (pair? cur)) true
      (do
        (emit "WEB-ATOM" (web-atom-str (car cur)))
        (web-emit-atoms (cdr cur)))))
(web-emit-atoms (web-obs-atoms pv-obs ()))
(emit "WEB-OBS" (l-len pv-obs))
(emit "WEB-PROV" (l-len pv-prov))
(emit "WEB-RT" (web-obs-roundtrip pv-obs))
