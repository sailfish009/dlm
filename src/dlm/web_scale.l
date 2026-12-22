;;; web_scale.l — dlm 0.0570: data-scale ladder in the DLM REPL.
;;; Streams real cached web observations (data/web/web_scale_corpus.l) into
;;; kernel facts/provenance and learns content-keyed predicate frames from
;;; observed open_sem sentence<->atom pairs. Held-out pages measure mechanical
;;; parse filtering, template coverage, generation roundtrip and persistence.

(define pv-scale-cursor 0)
(define pv-scale-obs-n 0)
(define pv-scale-adm-n 0)
(define pv-scale-rej-n 0)
(define pv-scale-template-list ())
(define pv-scale-prov-pages 0)
(define *scale-prev-repl-hook* *extra-repl-hook*)

(define-function scale-append (xs ys)
  (if (not (pair? xs)) ys (cons (car xs) (scale-append (cdr xs) ys))))

(define-function scale-page (idx)
  (if (or (< idx 0) (>= idx (l-len WEB-SCALE-CORPUS))) ()
      (l-nth WEB-SCALE-CORPUS idx)))

(define-function scale-template-key (pred arity kind)
  (bc-fnv1a (concat-strings (symbol->string pred) "|" (number->string arity) "|" kind)))

(define-function scale-find-tmpl (pred arity kind cur)
  (if (not (pair? cur)) ()
      (let ((e (car cur)))
        (if (and (equal (l-nth e 1) pred) (= (l-nth e 2) arity)
                 (equal (l-nth e 3) kind))
            e
            (scale-find-tmpl pred arity kind (cdr cur))))))

(define-function scale-tmpl-by-key (key cur)
  (if (not (pair? cur)) ()
      (if (equal (l-nth (car cur) 0) key) (car cur)
          (scale-tmpl-by-key key (cdr cur)))))

(define-function scale-update-tmpl (pred arity kind)
  (let* ((key (scale-template-key pred arity kind))
         (old (scale-find-tmpl pred arity kind pv-scale-template-list)))
    (if (pair? old)
        (do
          (set pv-scale-template-list
               (scale-map-replace key
                 (list key pred arity kind 65536 (+ 1 (l-nth old 5)) (+ 1 (l-nth old 6)))
                 pv-scale-template-list ()))
          'updated)
        (do
          (set pv-scale-template-list
               (scale-append pv-scale-template-list
                 (list (list key pred arity kind 65536 1 1))))
          'new))))

(define-function scale-map-replace (key rec cur acc)
  (if (not (pair? cur)) acc
      (let ((e (car cur)))
        (if (equal (l-nth e 0) key)
            (scale-append (scale-append acc (list rec)) (cdr cur))
            (scale-map-replace key rec (cdr cur) (scale-append acc (list e)))))))

(define-function scale-learn-obs (obs)
  (let ((atom (car obs)) (kind (l-nth obs 2)))
    (scale-update-tmpl (l-pred atom) (l-len (l-args atom)) kind)))

(define-function scale-obs-known? (atom cur)
  (if (not (pair? cur)) false
      (if (equal atom (l-nth (car cur) 0)) true
          (scale-obs-known? atom (cdr cur)))))

(define-function scale-add-atom (atom prov)
  (if (scale-obs-known? atom pv-obs)
      (set pv-scale-rej-n (+ pv-scale-rej-n 1))
      (if (any-violation (list atom))
          (set pv-scale-rej-n (+ pv-scale-rej-n 1))
          (do
            (set pv-oturn (+ pv-oturn 1))
            (set pv-sfacts (l-append pv-sfacts
              (list (l-fact (concat-strings "ws" (number->string pv-oturn)) atom))))
            (set pv-obs (l-append pv-obs (list (list atom prov "webscale"))))
            (set pv-scale-adm-n (+ pv-scale-adm-n 1))))))

(define-function scale-load-page (idx)
  (let* ((p (scale-page idx)) (prov (l-nth p 1)) (obslist (l-nth p 2)))
    (set pv-prov (l-append pv-prov (list prov)))
    (set pv-scale-prov-pages (+ pv-scale-prov-pages 1))
    (let ((cur obslist))
      (while (pair? cur)
        (let ((obs (car cur)))
          (set pv-scale-obs-n (+ pv-scale-obs-n 1))
          (scale-add-atom (car obs) prov)
          (scale-learn-obs obs))
        (set cur (cdr cur))))))

(define-function scale-load (k)
  (let ((i 0))
    (while (and (< i k) (< pv-scale-cursor (l-len WEB-SCALE-CORPUS)))
      (scale-load-page pv-scale-cursor)
      (set pv-scale-cursor (+ pv-scale-cursor 1))
      (set i (+ i 1))))
  (scale-status))

(define-function scale-status ()
  (list 'scalestatus 'pages pv-scale-cursor 'obs pv-scale-obs-n
        'admitted pv-scale-adm-n 'rejected pv-scale-rej-n
        'templates (l-len pv-scale-template-list)
        'prov (l-len pv-prov)))

;;; shared predicate frame sentence built from learned template kind
(define-function scale-say-atom (atom)
  (let* ((pred (l-pred atom)) (args (l-args atom)) (n (l-len args)))
    (let ((tm (let ((cur pv-scale-template-list) (hit ()))
                (while (and (pair? cur) (not (pair? hit)))
                  (if (and (equal (l-nth (car cur) 1) pred) (= (l-nth (car cur) 2) n))
                      (set hit (car cur)))
                  (set cur (cdr cur)))
                hit)))
      (if (not (pair? tm))
          (web-say-atom atom)
          (let ((kind (l-nth tm 3)))
            (cond
              ((equal kind "have")
               (concat-strings (web-term-str (l-nth args 0)) " has "
                               (web-term-str (l-nth args 1)) "."))
              ((equal kind "can")
               (if (= n 3)
                   (concat-strings (web-term-str (l-nth args 0)) " can "
                                   (web-term-str (l-nth args 1)) " "
                                   (web-term-str (l-nth args 2)) ".")
                   (concat-strings (web-term-str (l-nth args 0)) " can "
                                   (web-term-str (l-nth args 1)) ".")))
              ((equal kind "copula")
               (if (= n 1)
                   (concat-strings (web-term-str (l-nth args 0)) " is "
                                   (symbol->string pred) ".")
                   (if (equal pred 'in)
                       (concat-strings (web-term-str (l-nth args 0)) " is in "
                                       (web-term-str (l-nth args 1)) ".")
                       (concat-strings (web-term-str (l-nth args 0)) " is "
                                       (symbol->string pred) " "
                                       (web-term-str (l-nth args 1)) "."))))
              ((equal kind "svo")
               (if (= n 2)
                   (concat-strings (web-term-str (l-nth args 0)) " "
                                   (symbol->string pred) " "
                                   (web-term-str (l-nth args 1)) ".")
                   (web-say-atom atom)))
              (else (web-say-atom atom))))))))

;;; parse = mechanical os-term candidates filtered by learned predicate frame
(define-function scale-filter-atoms (atoms kind acc)
  (if (not (pair? atoms)) acc
      (let* ((a (car atoms))
             (tm (scale-find-tmpl (l-pred a) (l-len (l-args a)) kind pv-scale-template-list)))
        (if (pair? tm)
            (scale-filter-atoms (cdr atoms) kind (scale-append acc (list a)))
            (scale-filter-atoms (cdr atoms) kind acc)))))

(define-function scale-parse (sentence)
  (let* ((tm (os-term (os-nt sentence))))
    (if (and (pair? tm) (pair? (car tm)))
        (scale-filter-atoms (car tm)
          (if (symbol? (l-nth tm 1)) (symbol->string (l-nth tm 1)) (l-nth tm 1)) ())
        ())))

(define-function scale-parse-exact? (sentence atom)
  (let ((as (scale-parse sentence)))
    (if (pair? as) (mem? atom as) false)))

(define-function scale-mech-parse-exact? (sentence atom)
  (let* ((tm (os-term (os-nt sentence))))
    (if (and (pair? tm) (pair? (car tm)) (mem? atom (car tm))) true false)))

(define-function scale-gen-roundtrip? (atom)
  (let ((sent (scale-say-atom atom)))
    (let ((tm (os-term (os-nt sent))))
      (if (and (pair? tm) (pair? (car tm)) (mem? atom (car tm))) true false))))

(define-function scale-mech-gen-roundtrip? (atom)
  (let ((sent (web-say-atom atom)))
    (let ((tm (os-term (os-nt sent))))
      (if (and (pair? tm) (pair? (car tm)) (mem? atom (car tm))) true false))))

;;; held-out = fixed pages 11..16 (6 pages)
(define-function scale-eval-loop (idx end lop mop gcov grt gex mrt mex)
  (if (>= idx end)
      (list lop mop gcov grt gex mrt mex)
      (let* ((p (scale-page idx)) (obslist (l-nth p 2)) (cur obslist))
        (while (pair? cur)
          (let* ((obs (car cur)) (atom (car obs)) (sent (l-nth obs 1)))
            (if (scale-parse-exact? sent atom) (set lop (+ lop 1)))
            (if (scale-mech-parse-exact? sent atom) (set mop (+ mop 1)))
            (let ((tm (let ((cs pv-scale-template-list) (hit ()))
                        (while (and (pair? cs) (not (pair? hit)))
                          (if (and (equal (l-nth (car cs) 1) (l-pred atom))
                                   (= (l-nth (car cs) 2) (l-len (l-args atom))))
                              (set hit (car cs)))
                          (set cs (cdr cs)))
                        hit)))
              (if (pair? tm)
                  (do
                    (set gcov (+ gcov 1))
                    (if (scale-gen-roundtrip? atom) (set grt (+ grt 1)))
                    (if (equal (os-nt (scale-say-atom atom)) (os-nt sent))
                        (set gex (+ gex 1))))
                  ()))
            (if (scale-mech-gen-roundtrip? atom) (set mrt (+ mrt 1)))
            (if (equal (os-nt (web-say-atom atom)) (os-nt sent))
                (set mex (+ mex 1))))
          (set cur (cdr cur)))
        (scale-eval-loop (+ idx 1) end lop mop gcov grt gex mrt mex))))

(define-function scale-eval ()
  (let ((r (scale-eval-loop 11 17 0 0 0 0 0 0 0)))
    (list 'scaleeval 'pages pv-scale-cursor 'obs pv-scale-obs-n
          'admitted pv-scale-adm-n 'rejected pv-scale-rej-n
          'templates (l-len pv-scale-template-list)
          'prov (l-len pv-prov)
          'lparse (car r) 'mparse (car (cdr r))
          'gencov (car (cdr (cdr r))) 'genrt (car (cdr (cdr (cdr r))))
          'genexact (car (cdr (cdr (cdr (cdr r)))))
          'mgenrt (car (cdr (cdr (cdr (cdr (cdr r))))))
          'mgenexact (car (cdr (cdr (cdr (cdr (cdr (cdr r))))))))))

(define-function scale-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":scaleload")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":scaleload K")
           (let ((s (car (cdr toks))))
             (let ((k (if (equal s "1") 1
                          (if (equal s "2") 2
                              (if (equal s "4") 4
                                  (if (equal s "5") 5 2))))))
               (scale-load k)))))
      ((equal c ":scaleeval") (scale-eval))
      ((equal c ":scalestatus") (scale-status))
      ((equal c ":scalereset")
       (do (set pv-scale-cursor 0) (set pv-scale-obs-n 0) (set pv-scale-adm-n 0)
           (set pv-scale-rej-n 0) (set pv-scale-template-list ())
           (set pv-scale-prov-pages 0) (scale-status)))
      (else (list 'unknown c)))))

(define-function scale-write-state (fd)
  (wstr "(set pv-scale-cursor " fd 0) (wstr (number->string pv-scale-cursor) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-scale-obs-n " fd 0) (wstr (number->string pv-scale-obs-n) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-scale-adm-n " fd 0) (wstr (number->string pv-scale-adm-n) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-scale-rej-n " fd 0) (wstr (number->string pv-scale-rej-n) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-scale-template-list " fd 0) (ax-write-val pv-scale-template-list fd) (wstr ")\n" fd 0)
  'ok)

(define-function scale-reset-state ()
  (set pv-scale-cursor 0) (set pv-scale-obs-n 0) (set pv-scale-adm-n 0)
  (set pv-scale-rej-n 0) (set pv-scale-template-list ()) (set pv-scale-prov-pages 0))

(set *extra-save-hook* (l-append *extra-save-hook* (list (lambda (fd) (scale-write-state fd)))))
(set *extra-load-reset* (l-append *extra-load-reset* (list (lambda () (scale-reset-state)))))
(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (scale-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *scale-prev-repl-hook*)
              ((car *scale-prev-repl-hook*) toks)
              r)
          r)))))
