;;; dlm_v0.0878 — KLEE-inspired merged conditional rule blocks
;;; Replaces 13 individual overlay rules with 3 guarded blocks:
;;; merged_lex, merged_grammar, merged_guards. Payload-identical to di-answer.
(define *mg-lex?* false)
(define *mg-grammar?* false)
(define *mg-guards?* false)

(define-function mg-allowed (n)
  (u-in? n '("merged_lex" "merged_grammar" "merged_guards")))

(define-function mg-has-any (toks ws)
  (let ((cur ws) (hit false))
    (while (and (pair? cur) (not hit))
      (if (dm-has toks (car cur)) (set hit true) ())
      (set cur (cdr cur)))
    hit))

(define-function mg-map-lex (w)
  (cond
    ((equal w "physician") "doctor")
    ((equal w "enjoy") "like")
    ((equal w "fond") "like")
    ((equal w "taste") "like")
    ((equal w "submarines") "submarine")
    ((equal w "smiled") "smile")
    ((equal w "laughed") "laugh")
    ((equal w "mentioned") "say")
    (else w)))

(define-function mg-map-tokens (toks)
  (if (not *mg-lex?*) toks
    (let ((cur toks) (out ()))
      (while (pair? cur)
        (push out (mg-map-lex (car cur)))
        (set cur (cdr cur)))
      (list-reverse out))))

(define-function mg-contraction-word? (w)
  (u-in? w '("isn" "aren" "wasn" "weren" "doesn" "didn" "don"
             "hasn" "haven" "couldn" "wouldn" "shouldn")))

(define-function mg-map-contractions (toks)
  (let ((cur toks) (out ()))
    (while (pair? cur)
      (push out (if (mg-contraction-word? (car cur)) "not" (car cur)))
      (set cur (cdr cur)))
    (list-reverse out)))

(define-function mg-replace-word (toks from to)
  (let ((cur toks) (out ()))
    (while (pair? cur)
      (push out (if (equal (car cur) from) to (car cur)))
      (set cur (cdr cur)))
    (list-reverse out)))

(define-function mg-statement-template (toks)
  (let* ((n (list-length toks)) (t0 (dm-get-opt toks 0)) (t1 (dm-get-opt toks 1)))
    (if (and (>= n 4) (equal t0 "i") (or (equal t1 "laugh") (equal t1 "smile")))
        (let* ((iwhen (u-index-of "when" toks)) (ibecause (u-index-of "because" toks))
               (idx (if (>= iwhen 0) iwhen ibecause)))
          (if (and (>= idx 0) (< (+ idx 1) n))
              (vl-append (u-drop toks (+ idx 1)) (list "made" "me" t1))
            toks))
      toks)))

(define-function mg-rewrite-tokens (toks)
  (let* ((mapped0 (mg-map-tokens toks))
         (mapped (if *mg-grammar?* (mg-map-contractions mapped0) mapped0))
         (m2 (if (and *mg-grammar?*
                      (dm-has mapped "what") (dm-has mapped "did") (dm-has mapped "i")
                      (dm-has mapped "mention") (dm-has mapped "made") (dm-has mapped "me")
                      (or (dm-has mapped "laugh") (dm-has mapped "smile")))
                 (mg-replace-word mapped "mention" "say")
               mapped)))
    (if *mg-grammar?* (mg-statement-template m2) m2)))

(define-function mg-rewrite-string (s)
  (let* ((q (u-contains? s "?"))
         (toks0 (u-words (u-norm s)))
         (toks1 (mg-rewrite-tokens toks0))
         (out (u-join toks1 " ")))
    (if q (concat-strings out " ?") out)))

(define-function mg-qualifier-guard? (toks)
  (and *mg-guards?*
       (dm-has toks "book")
       (mg-has-any toks (list "who" "author" "wrote" "title" "called" "name"))
       (mg-has-any toks (list "about" "on" "regarding" "concerning"))
       (not (mg-has-any toks (list "ocean" "life" "hidden")))))

(define-function mg-abstain-payload (act focus key response)
  (concat-strings "STATUS=abstain|ACT=" act
                  "|QTYPE=none|FOCUS=" focus
                  "|PRED=none|POLARITY=pos|QUANT=none|VALUE=unknown|EVIDENCE=" key
                  "|STANCE=unsupported|MOVE=abstain|RESPONSE=" response))

(define-function mg-answer (s)
  (let* ((q (u-contains? s "?"))
         (rewritten (mg-rewrite-string s))
         (toks (u-words (u-norm rewritten))))
    (if (mg-qualifier-guard? toks)
        (mg-abstain-payload "question" "qualified_book" "missing:book_qualifier"
          "I don't have a symbolic representation for that book question yet, so I can't answer it.")
      (let* ((payload (dm-answer rewritten))
             (rpos (u-find-substr payload "|RESPONSE=" 0))
             (resp (if (>= rpos 0) (vl-substr payload (+ rpos 10) (string-length payload)) "")))
        (if (and *mg-guards?* (equal resp ""))
            (mg-abstain-payload (if q "question" "statement") "empty_response" "none"
              "I don't have a symbolic representation for that statement yet, so I can't answer it.")
          payload)))))

(defcmd ":mgreset" (args)
  (begin (set *mg-lex?* false) (set *mg-grammar?* false) (set *mg-guards?* false)
         (list 'mgreset "ok")))
(defcmd ":mgenable" (args)
  (let ((n (dm-get-opt args 0)))
    (cond
      ((not (mg-allowed n)) (list 'mgenable (concat-strings "rejected|unknown_block|" n)))
      ((equal n "merged_lex") (begin (set *mg-lex?* true) (list 'mgenable "enabled|merged_lex")))
      ((equal n "merged_grammar") (begin (set *mg-grammar?* true) (list 'mgenable "enabled|merged_grammar")))
      ((equal n "merged_guards") (begin (set *mg-guards?* true) (list 'mgenable "enabled|merged_guards")))
      (else (list 'mgenable "rejected")))))
(defcmd ":mgstatus" (args)
  (list 'mgstatus (concat-strings "lex=" (if *mg-lex?* "1" "0")
                                  "|grammar=" (if *mg-grammar?* "1" "0")
                                  "|guards=" (if *mg-guards?* "1" "0"))))
(defcmd ":mganswer" (args)
  (let ((s (gd-argstr args)))
    (list 'mganswer (mg-answer s))))
