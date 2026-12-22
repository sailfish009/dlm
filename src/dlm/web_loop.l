;;; web_loop.l — dlm 0.0566: cached web search -> nondeterministic extraction ->
;;; kernel consistency gate -> mechanical answer generation / roundtrip.
;;; Maru nondet primitives choice-of-list/choice-bind/choice-take provide the
;;; bounded branching stream; deterministic mode reads only the top page.

(define-function web-pages-for (q cur acc)
  (if (not (pair? cur)) acc
      (if (equal (car (car cur)) q)
          (web-pages-for q (cdr cur) (l-append acc (list (car cur))))
          (web-pages-for q (cdr cur) acc))))

(define-function web-term-str (x)
  (if (string? x) x (symbol->string x)))

(define-function web-atom-str (a)
  (let ((out (symbol->string (l-pred a))) (cur (l-args a)))
    (while (pair? cur)
      (set out (concat-strings out ":" (web-term-str (car cur))))
      (set cur (cdr cur)))
    out))

(define-function web-page-atoms (page)
  (let ((sents (split-sents (clean-html (l-nth page 2))))
        (out ()) (cur ()))
    (set cur sents)
    (while (pair? cur)
      (let ((tm (os-term (os-nt (car cur)))))
        (if (pair? tm)
            (let ((ats (car tm)))
              (while (pair? ats)
                (let ((a (car ats)))
                  (if (and (l-atom? a) (not (mem? a out)))
                      (set out (l-append out (list a)))))
                (set ats (cdr ats))))))
      (set cur (cdr cur)))
    out))

;;; nondeterministic candidate stream over (atom page-url) pairs
(define-function web-cand-stream (pages)
  (choice-bind (choice-of-list pages)
    (lambda (p)
      (choice-map (lambda (a) (list a (l-nth p 1)))
                  (choice-of-list (web-page-atoms p))))))

(define-function web-inc (a counts)
  (if (not (pair? counts)) (list (list a 1))
      (if (equal a (car (car counts)))
          (cons (list a (+ 1 (car (cdr (car counts))))) (cdr counts))
          (cons (car counts) (web-inc a (cdr counts))))))

(define-function web-supported (counts thr acc)
  (if (not (pair? counts)) acc
      (if (>= (car (cdr (car counts))) thr)
          (web-supported (cdr counts) thr (l-append acc (list (car (car counts)))))
          (web-supported (cdr counts) thr acc))))

(define-function web-scan-nondet (pages budget)
  (let ((taken (choice-take budget (web-cand-stream pages)))
        (counts ()) (n 0))
    (while (pair? taken)
      (set counts (web-inc (car (car taken)) counts))
      (set n (+ n 1))
      (set taken (cdr taken)))
    (list counts n)))

(define-function web-say-atom (a)
  (let ((p (l-pred a)) (as (l-args a)) (n (l-len (l-args a))))
    (cond
      ((equal p 'have)
       (if (= n 2)
           (concat-strings (web-term-str (l-nth as 0)) " has "
                           (web-term-str (l-nth as 1)) ".")
           (concat-strings (web-term-str (l-nth as 0)) " has.")))
      ((equal p 'can)
       (if (= n 3)
           (concat-strings (web-term-str (l-nth as 0)) " can "
                           (web-term-str (l-nth as 1)) " "
                           (web-term-str (l-nth as 2)) ".")
           (if (= n 2)
               (concat-strings (web-term-str (l-nth as 0)) " can "
                               (web-term-str (l-nth as 1)) ".")
               (concat-strings (web-term-str (l-nth as 0)) " can."))))
      ((equal p 'in)
       (if (= n 2)
           (concat-strings (web-term-str (l-nth as 0)) " is in "
                           (web-term-str (l-nth as 1)) ".")
           (concat-strings (web-term-str (l-nth as 0)) " is in.")))
      ((= n 1)
       (concat-strings (web-term-str (l-nth as 0)) " is "
                       (symbol->string p) "."))
      ((= n 2)
       (concat-strings (web-term-str (l-nth as 0)) " "
                       (symbol->string p) " "
                       (web-term-str (l-nth as 1)) "."))
      (else (concat-strings (symbol->string p) ".")))))

(define-function web-say-list (atoms sep acc)
  (if (not (pair? atoms)) acc
      (web-say-list (cdr atoms) sep
        (concat-strings acc (if (equal acc "") "" sep) (web-say-atom (car atoms))))))

(define-function web-admit-one (atom q url)
  (cond
    ((mem? atom (pv-closed))
     (list 'reject atom 'duplicate))
    ((any-violation (list atom))
     (list 'reject atom 'prohibited))
    (else
     (let ()
       (set pv-oturn (+ pv-oturn 1))
       (set pv-sfacts
            (l-append pv-sfacts
                      (list (l-fact (concat-strings "w" (number->string pv-oturn)) atom))))
       (set pv-obs (l-append pv-obs (list (list atom url "websearch"))))
       (set pv-prov
            (l-append pv-prov
                      (list (concat-strings "websearch " q " " url " " (web-atom-str atom)))))
       (list 'admit atom)))))

(define-function web-admit-list (atoms q url acc-a acc-r)
  (if (not (pair? atoms)) (list acc-a acc-r)
      (let ((r (web-admit-one (car atoms) q url)))
        (if (equal (car r) 'admit)
            (web-admit-list (cdr atoms) q url (l-append acc-a (list (car atoms))) acc-r)
            (web-admit-list (cdr atoms) q url acc-a (l-append acc-r (list (car atoms))))))))

(define-function web-roundtrip-atom? (a)
  (let ((tm (os-term (os-nt (web-say-atom a)))))
    (and (pair? tm) (mem? a (car tm)))))

(define-function web-roundtrip-all (atoms)
  (if (not (pair? atoms)) true
      (if (web-roundtrip-atom? (car atoms))
          (web-roundtrip-all (cdr atoms))
          false)))

(define-function web-obs-atoms (cur acc)
  (if (not (pair? cur)) acc
      (web-obs-atoms (cdr cur) (l-append acc (list (l-nth (car cur) 0))))))

(define-function web-obs-roundtrip (cur)
  (if (not (pair? cur)) true
      (if (web-roundtrip-atom? (l-nth (car cur) 0))
          (web-obs-roundtrip (cdr cur))
          false)))

(define-function web-run (q mode)
  (let ((pages (web-pages-for q WEB-CORPUS ())))
    (if (not (pair? pages))
        (list 'websearch 'no-match q)
        (if (= mode 1)
            ;; deterministic baseline: top-ranked page only, all unique atoms
            (let* ((top (car pages))
                   (atoms (web-page-atoms top))
                   (res (web-admit-list atoms q (l-nth top 1) () ()))
                   (acc (car res)) (rej (cadr res)))
              (list 'websearch 'mode 'det 'query q 'pages 1
                    'expansions (l-len atoms) 'candidates (l-len atoms)
                    'admitted (l-len acc) 'rejected (l-len rej)
                    'answer (web-say-list acc "; " "")
                    'roundtrip (web-roundtrip-all acc)))
            ;; nondeterministic arm: choice stream across pages, support >= 2
            (let* ((scan (web-scan-nondet pages 64))
                   (counts (car scan))
                   (expansions (car (cdr scan)))
                   (atoms (web-supported counts 2 ()))
                   (res (web-admit-list atoms q (concat-strings "cache://search/" q) () ()))
                   (acc (car res)) (rej (cadr res)))
              (list 'websearch 'mode 'nondet 'query q 'pages (l-len pages)
                    'expansions expansions 'candidates (l-len atoms)
                    'admitted (l-len acc) 'rejected (l-len rej)
                    'answer (web-say-list acc "; " "")
                    'roundtrip (web-roundtrip-all acc)))))))

(define-function web-match-topic (cur topic acc)
  (if (not (pair? cur)) acc
      (if (>= (str-index-of (web-atom-str (l-nth (car cur) 0)) topic 0) 0)
          (web-match-topic (cdr cur) topic (l-append acc (list (l-nth (car cur) 0))))
          (web-match-topic (cdr cur) topic acc))))

(define-function web-ask-answer (topic)
  (let ((ats (web-match-topic pv-obs topic ())))
    (if (pair? ats)
        (web-say-list ats "; " "")
        "I do not know yet.")))

(define-function web-meta-line (toks)
  (let ((c (car toks)) (q (car (cdr toks))))
    (cond
      ((equal c ":websearch")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":websearch QUERY")
           (web-run q 0)))
      ((equal c ":websearch-det")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":websearch-det QUERY")
           (web-run q 1)))
      ((equal c ":webask")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":webask TOPIC")
           (web-ask-answer q)))
      ((equal c ":webfetch")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":webfetch TITLE")
           (let ((url (concat-strings "/api/rest_v1/page/summary/" q)))
             (list 'webfetch q (dlm 'https-open "simple.wikipedia.org" 443 url)))))
      ((equal c ":provenance")
       (list 'provenance (l-len pv-prov) pv-prov))
      (else (list 'unknown c)))))

(set *extra-repl-hook* (list (lambda (toks) (web-meta-line toks))))
