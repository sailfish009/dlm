;;; web_dialog.l — dlm 0.0617: autonomous nondet live web acquisition ->
;;; surface-template learning -> multi-turn grounded dialogue in DLM REPL.
;;; All choice/fetch/learning/reasoning/answering runs in Maru Lisp here.

(define WD-TITLES (list "Water" "France" "Ice" "Acid" "Atom" "Cell" "Carbon" "Cloud"))

(define pv-wd-templates ())
(define pv-wd-cursor 0)
(define pv-wd-titles ())
(define pv-wd-src-map ())
(define pv-wd-branches ())
(define pv-wd-fetch-log ())
(define pv-wd-hidden ())
(define pv-wd-last-topic "")
(define pv-wd-turns 0)
(define pv-wd-live-ok 0)
(define pv-wd-cache-ok 0)
(define pv-wd-saved-flag 0)
(define pv-wd-saved-sfacts ())
(define pv-wd-saved-obs ())
(define pv-wd-saved-prov ())
(define pv-wd-saved-oturn 0)
(define *wd-prev-repl-hook* *extra-repl-hook*)
(define *wd-prev-input-hook* *extra-input-hook*)

(define-function wd-member? (x xs) (l-member? x xs))
(define-function wd-len (xs) (l-len xs))

(define-function wd-str-rev (s)
  (let ((n (string-length s)) (i 0) (acc ()))
    (while (< i n) (set acc (cons (string-at s i) acc)) (set i (+ i 1)))
    (if (pair? acc) (list->string (os-rev acc ())) "")))

(define-function wd-has-qmark? (s)
  (let ((n (string-length s)) (i 0) (hit false))
    (while (and (< i n) (not hit))
      (if (= (string-at s i) 63) (set hit true)) (set i (+ i 1)))
    hit))

(define-function wd-stop? (w)
  (or (os-stop w)
      (wd-member? w (list "what" "where" "who" "which" "tell" "me"
                          "about" "list" "else" "more" "like" "kind"
                          "type" "please" "do" "does" "did" "?"))))

(define-function wd-has? (w toks) (wd-member? w toks))

(define-function wd-topics (toks acc)
  (if (not (pair? toks)) acc
      (wd-topics (cdr toks)
        (if (wd-stop? (car toks)) acc
            (if (wd-member? (car toks) acc) acc
                (l-append acc (list (car toks))))))))

(define-function wd-intent (toks)
  (cond
    ((wd-has? "where" toks) "where")
    ((wd-has? "who" toks) "who")
    ((wd-has? "can" toks) "can")
    ((wd-has? "does" toks) "do")
    (else "what")))

(define-function wd-pronoun? (toks)
  (let ((cur toks) (hit false))
    (while (and (pair? cur) (not hit))
      (if (wd-member? (car cur) (list "it" "its" "they" "them" "that" "this" "those"))
          (set hit true))
      (set cur (cdr cur)))
    hit))

(define-function wd-key (pred arity pat)
  (bc-fnv1a (concat-strings (symbol->string pred) "|" (number->string arity) "|"
                            (lang-pattern-str pat ""))))

(define-function wd-template-add (atom sent)
  (let* ((pat (lang-induce atom sent))
         (pred (l-pred atom)) (arity (l-len (l-args atom))))
    (if (not (pair? pat)) false
        (let ((key (wd-key pred arity pat)))
          (if (wd-template-key? key pv-wd-templates) false
              (begin
                (set pv-wd-templates
                     (l-append pv-wd-templates (list (list key pred arity pat))))
                true))))))

(define-function wd-template-key? (key cur)
  (let ((hit false))
    (while (and (pair? cur) (not hit))
      (if (equal key (l-nth (car cur) 0)) (set hit true))
      (set cur (cdr cur)))
    hit))

(define-function wd-learn-new-obs ()
  (let ((n (l-len pv-obs)) (added 0))
    (while (< pv-wd-cursor n)
      (let* ((o (l-nth pv-obs pv-wd-cursor))
             (atom (l-nth o 0)) (sent (l-nth o 1)))
        (if (wd-template-add atom sent) (set added (+ added 1))))
      (set pv-wd-cursor (+ pv-wd-cursor 1)))
    added))

(define-function wd-source-for (idx)
  (let ((cur pv-wd-src-map) (res ""))
    (while (pair? cur)
      (if (= (l-nth (car cur) 0) idx) (set res (l-nth (car cur) 1)))
      (set cur (cdr cur)))
    res))

(define-function wd-cache-page (title)
  (let ((cur WEB-LIVE-CORPUS) (hit ()))
    (while (and (pair? cur) (not (pair? hit)))
      (if (equal (l-nth (car cur) 0) title) (set hit (car cur)))
      (set cur (cdr cur)))
    hit))

(define-function wd-add-cache-title (title)
  (let* ((page (wd-cache-page title)))
    (if (not (pair? page)) false
        (let* ((obslist (l-nth page 2))
               (before (l-len pv-obs))
               (cur obslist))
          (set pv-prov (l-append pv-prov (list (l-nth page 1))))
          (while (pair? cur)
            (let* ((o (car cur)) (atom (l-nth o 0)) (sent (l-nth o 1))
                   (kind (l-nth o 2)))
              (set pv-oturn (+ pv-oturn 1))
              (set pv-sfacts
                   (l-append pv-sfacts
                             (list (l-fact (concat-strings "wdc" (number->string pv-oturn)) atom))))
              (set pv-obs (l-append pv-obs (list (list atom sent kind)))))
            (set cur (cdr cur)))
          (let ((i before) (n (l-len pv-obs)))
            (while (< i n)
              (set pv-wd-src-map
                   (l-append pv-wd-src-map (list (list i title "cache"))))
              (set i (+ i 1))))
          (set pv-wd-cache-ok (+ pv-wd-cache-ok 1))
          true))))

(define-function wd-fetch-title (title)
  (let* ((before (l-len pv-obs))
         (url (concat-strings "/api/rest_v1/page/summary/" title))
         (r (dlm 'https-open "simple.wikipedia.org" 443 url))
         (ok (and (pair? r) (equal (l-nth r 1) 'host)))
         (after (l-len pv-obs)))
    (if ok
        (begin
          (set pv-wd-live-ok (+ pv-wd-live-ok 1))
          (let ((i before) (n after))
            (while (< i n)
              (set pv-wd-src-map
                   (l-append pv-wd-src-map (list (list i title "live"))))
              (set i (+ i 1))))
          (let ((added (wd-learn-new-obs)))
            (set pv-wd-titles (l-append pv-wd-titles (list title)))
            (set pv-wd-fetch-log
                 (l-append pv-wd-fetch-log
                           (list (list title "live" 'ok (- after before) added))))
            (list 'ok title 'obs (- after before) 'templates added)))
        (if (wd-add-cache-title title)
            (let ((added (wd-learn-new-obs)))
              (set pv-wd-titles (l-append pv-wd-titles (list title)))
              (set pv-wd-fetch-log
                   (l-append pv-wd-fetch-log
                             (list (list title "cache" 'ok (- (l-len pv-obs) before) added))))
              (list 'cache title 'obs (- (l-len pv-obs) before) 'templates added))
            (begin
              (set pv-wd-fetch-log
                   (l-append pv-wd-fetch-log (list (list title "fail" 'fail 0 0))))
              (list 'fail title r))))))

(define-function wd-unfetched-titles ()
  (let ((cur WD-TITLES) (out ()))
    (while (pair? cur)
      (if (not (wd-member? (car cur) pv-wd-titles))
          (set out (l-append out (list (car cur)))))
      (set cur (cdr cur)))
    out))

(define-function wd-branch-stream (pool)
  (choice-bind (choice-of-list pool)
    (lambda (t)
      (choice-map (lambda (u) (list t u))
                  (choice-of-list pool)))))

(define-function wd-nondet-picks (pool k)
  (if (not (pair? pool))
      (list () ())
      (let* ((taken (choice-take (+ k 2) (wd-branch-stream pool)))
             (branches ()) (picks ()) (cur taken))
        (while (pair? cur)
          (let* ((pr (car cur)) (a (car pr)) (b (l-nth pr 1)))
            (set branches (l-append branches (list pr)))
            (if (and (< (l-len picks) k) (not (wd-member? a picks)))
                (set picks (l-append picks (list a))))
            (if (and (< (l-len picks) k) (not (wd-member? b picks)))
                (set picks (l-append picks (list b)))))
          (set cur (cdr cur)))
        (list picks branches))))

(define-function wd-first-k (pool k)
  (let ((out ()) (cur pool))
    (while (and (pair? cur) (< (l-len out) k))
      (set out (l-append out (list (car cur))))
      (set cur (cdr cur)))
    out))

(define-function wd-fetch-picks (picks log)
  (if (not (pair? picks)) (list log)
      (let ((r (wd-fetch-title (car picks))))
        (wd-fetch-picks (cdr picks) (l-append log (list r))))))

(define-function wd-collect (k mode)
  (let* ((pool (wd-unfetched-titles))
         (sel (if (= mode 1) (wd-nondet-picks pool k)
                  (list (wd-first-k pool k) ()))))
    (set pv-wd-branches (l-nth sel 1))
    (let* ((picks (l-nth sel 0))
           (rl (wd-fetch-picks picks ()))
           (log (l-nth rl 0)))
      (set pv-wd-cursor (l-len pv-obs))
      (list 'wdcollect 'mode mode 'picks (l-len picks)
            'branches (l-len pv-wd-branches)
            'pages (l-len pv-wd-titles)
            'live pv-wd-live-ok 'cache pv-wd-cache-ok
            'obs (l-len pv-obs) 'templates (l-len pv-wd-templates)))))

(define-function wd-found-template? (pred arity cur)
  (let ((hit false))
    (while (and (pair? cur) (not hit))
      (if (and (equal (l-nth (car cur) 1) pred) (= (l-nth (car cur) 2) arity))
          (set hit true))
      (set cur (cdr cur)))
    hit))

(define-function wd-tmpls-for (pred arity cur acc)
  (if (not (pair? cur)) acc
      (if (and (equal (l-nth (car cur) 1) pred) (= (l-nth (car cur) 2) arity))
          (wd-tmpls-for pred arity (cdr cur) (l-append acc (list (car cur))))
          (wd-tmpls-for pred arity (cdr cur) acc))))

(define-function wd-gen-ok? (s atom)
  (let ((tm (os-term (os-nt s))))
    (if (and (pair? tm) (pair? (car tm)) (mem? atom (car tm))) true false)))

(define-function wd-structural-word? (w)
  (wd-member? w (list "the" "a" "an" "is" "are" "was" "were" "of" "in" "on"
                      "at" "to" "from" "by" "with" "type" "kind" "has" "have"
                      "had" "can" "could" "and" "or" "for" "as" "that" "this"
                      "part" "one" "some" "any")))

(define-function wd-pattern-safe-loop (pat)
  (cond
    ((not (pair? pat)) true)
    ((string? (car pat))
     (if (wd-structural-word? (car pat)) (wd-pattern-safe-loop (cdr pat)) false))
    (else (wd-pattern-safe-loop (cdr pat)))))

(define-function wd-pattern-safe? (pat) (wd-pattern-safe-loop pat))

(define-function wd-safe-count (cur acc)
  (if (not (pair? cur)) acc
      (let ((n (if (wd-pattern-safe? (l-nth (car cur) 3)) (+ acc 1) acc)))
        (wd-safe-count (cdr cur) n))))

(define-function wd-tmpls-safe-for (pred arity cur acc)
  (if (not (pair? cur)) acc
      (if (and (equal (l-nth (car cur) 1) pred)
               (= (l-nth (car cur) 2) arity)
               (wd-pattern-safe? (l-nth (car cur) 3)))
          (wd-tmpls-safe-for pred arity (cdr cur) (l-append acc (list (car cur))))
          (wd-tmpls-safe-for pred arity (cdr cur) acc))))

(define-function wd-say-try (tmpls args atom)
  (if (not (pair? tmpls)) ()
      (let ((s (concat-strings (lang-render-pattern (l-nth (car tmpls) 3) args "") ".")))
        (if (wd-gen-ok? s atom) s
            (wd-say-try (cdr tmpls) args atom)))))

(define-function wd-say-atom (atom)
  (let* ((pred (l-pred atom)) (args (l-args atom))
         (ts (wd-tmpls-safe-for pred (l-len args) pv-wd-templates ()))
         (s (wd-say-try ts args atom)))
    (if (string? s) s (web-say-atom atom))))

(define-function wd-obs-index-of-scan (atom i cur)
  (if (not (pair? cur)) -1
      (if (equal atom (l-nth (car cur) 0)) i
          (wd-obs-index-of-scan atom (+ i 1) (cdr cur)))))

(define-function wd-atom-has (atom topic)
  (let ((cur (l-args atom)) (hit false))
    (while (and (pair? cur) (not hit))
      (if (and (string? (car cur)) (equal (car cur) topic)) (set hit true))
      (set cur (cdr cur)))
    hit))

(define-function wd-hidden? (topic)
  (wd-member? topic pv-wd-hidden))

(define-function wd-match-intent? (atom topic intent)
  (if (not (wd-atom-has atom topic)) false
      (if (equal intent "where") (equal (l-pred atom) 'in)
          (if (equal intent "can") (equal (l-pred atom) 'can)
              (if (equal intent "do") true true)))))

(define-function wd-source-add (t srcs)
  (if (or (not (string? t)) (equal t "") (wd-member? t srcs)) srcs
      (l-append srcs (list t))))

(define-function wd-ans-loop (i n topic intent out facts srcs)
  (if (>= i n) (list out facts srcs)
      (let* ((o (l-nth pv-obs i)) (atom (l-nth o 0)))
        (if (wd-match-intent? atom topic intent)
            (let ((s (wd-say-atom atom))
                  (src (wd-source-for i)))
              (wd-ans-loop (+ i 1) n topic intent
                           (if (equal out "") s (concat-strings out " " s))
                           (+ facts 1)
                           (wd-source-add src srcs)))
            (wd-ans-loop (+ i 1) n topic intent out facts srcs)))))

(define-function wd-join-list (xs sep out)
  (if (not (pair? xs)) out
      (wd-join-list (cdr xs) sep
                    (if (equal out "") (car xs)
                        (concat-strings out sep (car xs))))))

(define-function wd-ask-core (line emit? turn)
  (let* ((toks (os-nt line))
         (topic (car (wd-topics toks ())))
         (intent (wd-intent toks)))
    (if (and (not (string? topic)) (wd-pronoun? toks)
             (not (equal pv-wd-last-topic "")))
        (set topic pv-wd-last-topic))
    (let* ((hidden (and (string? topic) (wd-hidden? topic)))
           (r (if (or (not (string? topic)) hidden)
                  (list "" 0 ()) (wd-ans-loop 0 (l-len pv-obs) topic intent "" 0 ())))
           (ans (l-nth r 0)) (facts (l-nth r 1)) (srcs (l-nth r 2)))
      (if (= facts 0)
          (set ans "I do not know yet.")
          (set pv-wd-last-topic topic))
      (set pv-wd-turns (+ pv-wd-turns 1))
      (if emit?
          (begin
            (emit "WD-TURN" turn)
            (emit "WD-TOPIC" (if (string? topic) topic ""))
            (emit "WD-INTENT" intent)
            (emit "WD-FACTS" facts)
            (emit "WD-ABSTAIN" (if (= facts 0) "yes" "no"))
            (emit "WD-SOURCES" (wd-join-list srcs "," ""))
            (emit "WD-ANSWER" ans)))
      (list 'wdanswer 'topic (if (string? topic) topic "")
            'intent intent 'facts facts 'abstain (if (= facts 0) 'yes 'no)
            'sources srcs 'answer ans))))

(define-function wd-filter-facts (topic cur acc removed)
  (if (not (pair? cur)) (list acc removed)
      (let ((a (l-fact-atom (car cur))))
        (if (wd-atom-has a topic)
            (wd-filter-facts topic (cdr cur) acc (+ removed 1))
            (wd-filter-facts topic (cdr cur) (l-append acc (list (car cur))) removed)))))

(define-function wd-retract (topic)
  (let* ((r (wd-filter-facts topic pv-sfacts () 0))
         (newfacts (l-nth r 0)) (removed (l-nth r 1)))
    (set pv-sfacts newfacts)
    (if (not (wd-member? topic pv-wd-hidden))
        (set pv-wd-hidden (l-append pv-wd-hidden (list topic))))
    (if (equal pv-wd-last-topic topic) (set pv-wd-last-topic ""))
    (list 'wdretract topic 'removed removed 'hidden (l-len pv-wd-hidden)
          'facts (l-len pv-sfacts))))

(define-function wd-metrics ()
  (let ((i 0) (n (l-len pv-obs)) (cov 0) (rt 0) (ex 0))
    (while (< i n)
      (let* ((o (l-nth pv-obs i)) (atom (l-nth o 0)) (sent (l-nth o 1)))
        (if (wd-found-template? (l-pred atom) (l-len (l-args atom)) pv-wd-templates)
            (begin
              (set cov (+ cov 1))
              (let ((s (wd-say-atom atom)))
                (if (wd-gen-ok? s atom) (set rt (+ rt 1)))
                (if (equal (os-nt s) (os-nt sent)) (set ex (+ ex 1)))))))
      (set i (+ i 1)))
    (list 'wdmetrics 'pages (l-len pv-wd-titles) 'live pv-wd-live-ok
          'cache pv-wd-cache-ok 'obs n 'templates (l-len pv-wd-templates)
          'safe (wd-safe-count pv-wd-templates 0)
          'covered cov 'roundtrip rt 'exact ex)))

(define-function wd-status ()
  (list 'wdstatus 'pages (l-len pv-wd-titles) 'live pv-wd-live-ok
        'cache pv-wd-cache-ok 'obs (l-len pv-obs)
        'templates (l-len pv-wd-templates) 'branches (l-len pv-wd-branches)
        'hidden (l-len pv-wd-hidden) 'turns pv-wd-turns
        'lasttopic pv-wd-last-topic))

(define-function wd-reset ()
  (set pv-wd-templates ()) (set pv-wd-cursor 0) (set pv-wd-titles ())
  (set pv-wd-src-map ()) (set pv-wd-branches ()) (set pv-wd-fetch-log ())
  (set pv-wd-hidden ()) (set pv-wd-last-topic "") (set pv-wd-turns 0)
  (set pv-wd-live-ok 0) (set pv-wd-cache-ok 0)
  (wd-status))

(define-function wd-meta-line (toks)
  (let ((c (car toks)))
    (cond
      ((equal c ":wdcollect")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":wdcollect K MODE")
           (let* ((ks (car (cdr toks)))
                  (k (ld-parse-nat ks))
                  (ms (if (pair? (cdr (cdr toks))) (car (cdr (cdr toks))) "1"))
                  (mode (if (equal ms "0") 0 1)))
             (wd-collect (if (< k 1) 4 k) mode))))
      ((equal c ":wdstatus") (wd-status))
      ((equal c ":wdmetrics") (wd-metrics))
      ((equal c ":wdask")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":wdask QUESTION...")
           (wd-ask-core (lang-join-tokens (cdr toks) " ") 1 0)))
      ((equal c ":wdretract")
       (if (not (pair? (cdr toks))) (list 'error 'usage ":wdretract TOPIC")
           (wd-retract (car (cdr toks)))))
      ((equal c ":wdreset") (wd-reset))
      (else (list 'unknown c)))))

(define-function wd-input-hook (line toks)
  (if (and (> (string-length line) 0) (not (= (string-at line 0) 58)) (wd-has-qmark? line))
      (let ((r (wd-ask-core line 1 (+ pv-wd-turns 1))))
        r)
      ()))

(define-function wd-after-load ()
  (if (= pv-wd-saved-flag 1)
      (begin
        (set pv-sfacts pv-wd-saved-sfacts)
        (set pv-obs pv-wd-saved-obs)
        (set pv-prov pv-wd-saved-prov)
        (set pv-oturn pv-wd-saved-oturn)))
  'ok)

(define-function wd-write-state (fd)
  (wstr "(set pv-wd-templates " fd 0) (ax-write-val pv-wd-templates fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-titles " fd 0) (ax-write-val pv-wd-titles fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-src-map " fd 0) (ax-write-val pv-wd-src-map fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-branches " fd 0) (ax-write-val pv-wd-branches fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-fetch-log " fd 0) (ax-write-val pv-wd-fetch-log fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-hidden " fd 0) (ax-write-val pv-wd-hidden fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-last-topic " fd 0) (ax-write-val pv-wd-last-topic fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-cursor " fd 0) (wstr (number->string pv-wd-cursor) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-turns " fd 0) (wstr (number->string pv-wd-turns) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-live-ok " fd 0) (wstr (number->string pv-wd-live-ok) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-cache-ok " fd 0) (wstr (number->string pv-wd-cache-ok) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-saved-sfacts " fd 0) (ax-write-val pv-sfacts fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-saved-obs " fd 0) (ax-write-val pv-obs fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-saved-prov " fd 0) (ax-write-val pv-prov fd) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-saved-oturn " fd 0) (wstr (number->string pv-oturn) fd 0) (wstr ")\n" fd 0)
  (wstr "(set pv-wd-saved-flag 1)\n" fd 0)
  'ok)

(define-function wd-reset-state ()
  (set pv-wd-templates ()) (set pv-wd-cursor 0) (set pv-wd-titles ())
  (set pv-wd-src-map ()) (set pv-wd-branches ()) (set pv-wd-fetch-log ())
  (set pv-wd-hidden ()) (set pv-wd-last-topic "") (set pv-wd-turns 0)
  (set pv-wd-live-ok 0) (set pv-wd-cache-ok 0) (set pv-wd-saved-flag 0)
  (set pv-wd-saved-sfacts ()) (set pv-wd-saved-obs ())
  (set pv-wd-saved-prov ()) (set pv-wd-saved-oturn 0))

(set *extra-save-hook* (l-append *extra-save-hook* (list (lambda (fd) (wd-write-state fd)))))
(set *extra-load-reset* (l-append *extra-load-reset* (list (lambda () (wd-reset-state)))))
(set *extra-after-load* (l-append *extra-after-load* (list (lambda () (wd-after-load)))))
(set *extra-repl-hook*
  (list (lambda (toks)
    (let ((r (wd-meta-line toks)))
      (if (equal (car r) 'unknown)
          (if (pair? *wd-prev-repl-hook*) ((car *wd-prev-repl-hook*) toks) r)
          r)))))
(set *extra-input-hook*
  (list (lambda (line toks)
    (let ((r (wd-input-hook line toks)))
      (if (pair? r) r
          (if (pair? *wd-prev-input-hook*) ((car *wd-prev-input-hook*) line toks) ()))))))
