;;; dlm_v0.0867 - typed dialogue meaning IR, answer plans, and faithful NL realization
;;; Optional guide module. No model/S1. Small controlled semantic fragment:
;;; NL -> DM-IR -> typed store/dialogue context -> answer plan -> template realization.
(define *dm-store* ())
(define *dm-active-entity* "")
(define *dm-turn* 0)
(define *dm-last-status* "none")
(define *dm-user-cause* "")

(define-function dm-has (toks w) (u-in? w toks))

(define-function dm-get-opt (xs i)
  (if (< i (list-length xs)) (vl-nth xs i) ""))

(define-function dm-read-line (fd)
  (let ((buf ()) (c 0) (eof false) (done false))
    (while (not done)
      (set c (file-read-byte fd))
      (cond
        ((equal c ()) (set eof true) (set done true))
        ((= c 10) (set done true))
        ((= c 13) ())
        (else (push buf c))))
    (list eof (vl-chars->string (list-reverse buf)))))

(define-function dm-load-store (path)
  (let* ((fd (file-open path "r")) (n 0) (done false))
    (if (not fd) (error (concat-strings "dm-load-store: cannot open " path)) ())
    (while (not done)
      (let* ((lr (dm-read-line fd)) (eof (car lr)) (line (cadr lr)))
        (if eof (set done true)
          (let* ((parts (u-split-char line 9)) (key "") (value "") (sort "fact"))
            (when (pair? parts) (set key (u-trim (car parts))))
            (when (pair? (cdr parts)) (set value (u-trim (cadr parts))))
            (when (pair? (cddr parts)) (set sort (u-trim (car (cddr parts)))))
            (when (and (> (string-length key) 0) (> (string-length value) 0))
              (push *dm-store* (list key value sort))
              (set n (+ n 1)))))))
    (file-close fd)
    n))

(define-function dm-store-get (key)
  (let ((cur *dm-store*) (hit "") (done false))
    (while (and (pair? cur) (not done))
      (if (equal key (car (car cur)))
          (begin (set hit (vl-nth (car cur) 1)) (set done true)) ())
      (set cur (cdr cur)))
    hit))

(define-function dm-store-set (key value)
  (let ((cur *dm-store*) (out ()) (found false))
    (while (pair? cur)
      (if (equal key (car (car cur)))
          (begin (push out (list key value "dynamic")) (set found true))
        (push out (car cur)))
      (set cur (cdr cur)))
    (if found
        (set *dm-store* (list-reverse out))
      (set *dm-store* (cons (list key value "dynamic") *dm-store*)))))

(define-function dm-deictic (cause)
  (if (u-startswith? cause "my ")
      (concat-strings "your " (vl-substr cause 3 (string-length cause)))
    cause))

(define-function dm-before-word (toks w)
  (let* ((i (u-index-of w toks))
         (out ()))
    (if (< i 0) ""
      (begin
        (set out (u-take toks i))
        (dm-deictic (u-join out " "))))))

(define *dm-emotions* (list "laugh" "smile"))
(define *dm-meals* (list "breakfast" "lunch" "dinner"))
(define *dm-like-items* (list "tea" "coffee" "jazz"))

(define-function dm-first-in (toks ws)
  (let ((cur ws) (hit ""))
    (while (and (pair? cur) (equal hit ""))
      (if (dm-has toks (car cur)) (set hit (car cur)) ())
      (set cur (cdr cur)))
    hit))

(define-function dm-mention-arg (toks)
  (cond
    ((dm-has toks "anglerfish") "anglerfish")
    ((dm-has toks "submarine") "submarine")
    (else
     (let ((i (u-index-of "mention" toks)) (arg "") (n (list-length toks)))
       (when (>= i 0)
         (let ((j (+ i 1)))
           (while (and (< j n) (equal arg ""))
             (let ((w (vl-nth toks j)))
               (unless (or (equal w "a") (equal w "an") (equal w "the") (equal w "about"))
                 (set arg w)))
             (set j (+ j 1)))))
       arg))))

(define-function dm-like-items-of (toks)
  (let ((cur *dm-like-items*) (out ()))
    (while (pair? cur)
      (if (dm-has toks (car cur)) (push out (car cur)) ())
      (set cur (cdr cur)))
    (list-reverse out)))

;;; DM-IR fields: (status act qtype focus pred arg polarity quant key extra)
(define-function dm-parse (s)
  (let* ((norm (u-norm s)) (toks (u-words norm)) (n (list-length toks))
         (t0 (dm-get-opt toks 0)) (ev (dm-first-in toks *dm-emotions*))
         (meal (dm-first-in toks *dm-meals*)))
    (cond
      ((= n 0) (list "abstain" "question" "none" "unsupported" "none" "" "pos" "none" "none" ""))
      ;; user statement: "my ... made me <emotion>"
      ((and (not (equal ev "")) (dm-has toks "made") (dm-has toks "me")
            (not (dm-has toks "what")) (not (dm-has toks "did")))
       (list "ok" "statement" "none" (concat-strings "user_" ev "_cause") ev "user" "pos" "none"
             (concat-strings "user_" ev "_cause") (dm-before-word toks "made")))
      ;; unresolved pronoun without explicit referent
      ((and (or (dm-has toks "she") (dm-has toks "he") (dm-has toks "they"))
            (not (dm-has toks "what")))
       (let ((pron (if (dm-has toks "she") "she" (if (dm-has toks "he") "he" "they"))))
         (if (dm-has toks "doctor")
             (list "clarify" "question" "boolean" "unresolved_ref" "is_role" "doctor" "pos" "none" "none" pron)
           (list "clarify" "question" "boolean" "unresolved_ref" "none" "" "pos" "none" "none" pron))))
      ;; book mention / named mention argument
      ((and (or (not (equal (dm-mention-arg toks) "")) (dm-has toks "mention"))
            (or (dm-has toks "did") (u-contains? s "?")))
       (let* ((arg (dm-mention-arg toks))
              (has_ref (or (dm-has toks "book") (equal *dm-active-entity* "book")))
              (key (concat-strings "book_mentions_" arg)))
         (if has_ref
             (list "ok" "question" "boolean" "book_mentions" "mention" arg "pos" "none" key "book")
           (list "clarify" "question" "boolean" "book_mentions" "mention" arg "pos" "none" key "book"))))
      ;; recall what user said made them <emotion>
      ((and (not (equal ev "")) (dm-has toks "what")
            (or (dm-has toks "say") (dm-has toks "did")))
       (list "ok" "question" "cause" (concat-strings "recall_user_" ev) "recall" "user" "pos" "none"
             (concat-strings "user_" ev "_cause") ev))
      ;; what made you laugh/smile / what recently made you ...
      ((and (not (equal ev "")) (dm-has toks "what"))
       (list "ok" "question" "cause" (concat-strings ev "_cause") ev "speaker" "pos" "none"
             (concat-strings ev "_cause_recent") "speaker"))
      ;; meals and breakfast drinks
      ((not (equal meal ""))
       (if (dm-has toks "drink")
           (list "ok" "question" "value" (concat-strings meal "_drink") "drink" "speaker" "pos" "none"
                 (concat-strings meal "_drink") meal)
         (list "ok" "question" "value" meal "eat" "speaker" "pos" "none"
               (concat-strings meal "_today") meal)))
      ;; book author
      ((and (dm-has toks "book")
            (or (dm-has toks "who") (dm-has toks "wrote") (dm-has toks "author") (dm-has toks "writer")))
       (list "ok" "question" "entity" "book_author" "book_author" "book" "pos" "none" "book_author" "book"))
      ;; book title
      ((and (dm-has toks "book")
            (or (dm-has toks "called") (dm-has toks "name") (dm-has toks "title")))
       (list "ok" "question" "entity" "book_title" "book_title" "book" "pos" "none" "book_title" "book"))
      ;; role: doctor (are you a doctor / do you work as a doctor)
      ((and (dm-has toks "doctor")
            (or (and (dm-has toks "are") (dm-has toks "you"))
                (and (dm-has toks "work") (dm-has toks "as"))))
       (list "ok" "question" "boolean" "role" "is_role" "doctor" "pos" "none" "role" "doctor"))
      ;; role: human
      ((and (dm-has toks "human")
            (or (dm-has toks "are") (dm-has toks "you")))
       (list "ok" "question" "boolean" "is_human" "is_human" "human" "pos" "none" "is_human" "human"))
      ;; like / dislike / not like with lexically recognized items
      ((or (dm-has toks "like") (dm-has toks "dislike"))
       (let* ((polarity (if (or (dm-has toks "dislike") (dm-has toks "not")
                                 (and (dm-has toks "don") (dm-has toks "t"))) "neg" "pos"))
              (items (dm-like-items-of toks)))
         (cond
           ((= (list-length items) 2)
            (let ((a (vl-nth items 0)) (b (vl-nth items 1)))
              (list "ok" "question" "boolean" "like" "like" (u-join items ",") polarity "both"
                    "like_items" (u-join items ","))))
           ((= (list-length items) 1)
            (let ((it (vl-nth items 0)))
              (list "ok" "question" "boolean" "like" "like" it polarity "none"
                    (concat-strings "like_" it) it)))
           (else
            (list "abstain" "question" "none" "unsupported" "like" "" polarity "none" "none" "")))))
      ;; greeting / thanks
      ((u-in? t0 '("hi" "hello" "hey"))
       (list "ok" "greeting" "none" "greeting" "greet" "speaker" "pos" "none" "social" ""))
      ((or (u-in? t0 '("thanks" "thank"))
           (and (dm-has toks "thank") (dm-has toks "you")))
       (list "ok" "thanks" "none" "thanks" "thanks" "speaker" "pos" "none" "social" ""))
      (else
       (list "abstain" (if (u-contains? s "?") "question" "statement")
             "none" "unsupported" "none" "" "pos" "none" "none" "")))))

(define-function dm-field (p i)
  (if (< i (list-length p)) (vl-nth p i) ""))

(define-function dm-like-is-yes (item)
  (equal (dm-store-get (concat-strings "like_" item)) "yes"))

(define-function dm-plan-payload (status act qtype focus pred polarity quant value evidence stance move resp)
  (concat-strings "STATUS=" status
                  "|ACT=" act
                  "|QTYPE=" qtype
                  "|FOCUS=" focus
                  "|PRED=" pred
                  "|POLARITY=" polarity
                  "|QUANT=" quant
                  "|VALUE=" value
                  "|EVIDENCE=" evidence
                  "|STANCE=" stance
                  "|MOVE=" move
                  "|RESPONSE=" resp))

(define-function dm-answer (s)
  (let* ((p (dm-parse s))
         (status (dm-field p 0)) (act (dm-field p 1)) (qtype (dm-field p 2))
         (focus (dm-field p 3)) (pred (dm-field p 4)) (arg (dm-field p 5))
         (polarity (dm-field p 6)) (quant (dm-field p 7)) (extra (dm-field p 9))
         (val "") (ev "none") (stance "none") (move "answer") (resp ""))
    (set *dm-turn* (+ *dm-turn* 1))
    (cond
      ;; user statement stored in dialogue memory
      ((equal act "statement")
       (when (not (equal pred "none"))
         (set val extra) (set *dm-user-cause* extra)
         (dm-store-set (concat-strings "user_" pred "_cause") extra)
         (set ev (concat-strings "dialogue_memory:user_" pred "_cause"))
         (set stance "stored") (set move "store")
         (set resp (concat-strings "I will remember that " extra " made you " pred "."))))
      ((equal status "clarify")
       (set move "clarify") (set stance "underspecified") (set ev "none")
       (set val "unresolved")
       (set resp (if (equal focus "book_mentions")
                     "Which book do you mean? Could you clarify?"
                     (concat-strings "Who does " extra " refer to? Could you clarify?"))))
      ((equal status "abstain")
       (set move "abstain") (set stance "unsupported") (set ev "none") (set val "unknown")
       (set resp "I don't have a symbolic representation for that question yet, so I can't answer it."))
      ;; greeting / thanks
      ((equal act "greeting")
       (set val "hello") (set ev "social:greeting") (set stance "supported") (set move "greet")
       (set resp "Hello. I am a local symbolic assistant."))
      ((equal act "thanks")
       (set val "welcome") (set ev "social:thanks") (set stance "supported") (set move "acknowledge")
       (set resp "You are welcome."))
      ;; emotion cause (laugh/smile)
      ((and (equal act "question") (equal pred "laugh") (equal focus "laugh_cause"))
       (let ((v (dm-store-get "laugh_cause_recent")))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev "missing:laugh_cause_recent") (set val "unknown")
                    (set resp "I don't have a remembered laugh event in my symbolic store yet."))
           (begin (set val v) (set ev "store:laugh_cause_recent") (set stance "supported")
                  (set resp (concat-strings "The last thing that made me laugh was " v "."))))))
      ((and (equal act "question") (equal pred "smile") (equal focus "smile_cause"))
       (let ((v (dm-store-get "smile_cause_recent")))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev "missing:smile_cause_recent") (set val "unknown")
                    (set resp "I don't have a remembered smile event in my symbolic store yet."))
           (begin (set val v) (set ev "store:smile_cause_recent") (set stance "supported")
                  (set resp (concat-strings "The last thing that made me smile was " v "."))))))
      ;; recall user emotion cause
      ((u-startswith? focus "recall_user_")
       (let* ((emotion extra) (key (concat-strings "user_" emotion "_cause")) (v (dm-store-get key)))
         (if (equal v "")
             (begin (set status "clarify") (set move "clarify") (set stance "underspecified")
                    (set ev "missing:dialogue_memory") (set val "unknown")
                    (set resp "You have not told me what made you feel that way yet."))
           (begin (set val v) (set ev (concat-strings "dialogue_memory:" key))
                  (set stance "stored")
                  (set resp (concat-strings "You said " v " made you " emotion "."))))))
      ;; meal value (breakfast/lunch/dinner) or breakfast drink
      ((or (equal focus "breakfast") (equal focus "lunch") (equal focus "dinner"))
       (let ((key (concat-strings focus "_today")) (v ""))
         (set v (dm-store-get key))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev (concat-strings "missing:" key)) (set val "unknown")
                    (set resp "I don't have that meal event in my symbolic store yet."))
           (begin (set val v) (set ev (concat-strings "store:" key)) (set stance "supported")
                  (set resp (concat-strings "I had " v " for " focus " today."))))))
      ((u-contains? focus "drink")
       (let ((v (dm-store-get focus)))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev (concat-strings "missing:" focus)) (set val "unknown")
                    (set resp "I don't have that drink event in my symbolic store yet."))
           (begin (set val v) (set ev (concat-strings "store:" focus)) (set stance "supported")
                  (set resp (concat-strings "I had " v " to drink for " extra " today."))))))
      ;; book title
      ((equal focus "book_title")
       (let ((v (dm-store-get "book_title")))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev "missing:book_title") (set val "unknown")
                    (set resp "I don't have a book title in my symbolic store yet."))
           (begin (set val v) (set ev "store:book_title") (set stance "supported")
                  (set *dm-active-entity* "book")
                  (set resp (concat-strings "The book was called " v "."))))))
      ;; book author
      ((equal focus "book_author")
       (let ((v (dm-store-get "book_author")))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev "missing:book_author") (set val "unknown")
                    (set resp "I don't have a book author in my symbolic store yet."))
           (begin (set val v) (set ev "store:book_author") (set stance "supported")
                  (set *dm-active-entity* "book")
                  (set resp (concat-strings "The book was written by " v "."))))))
      ;; book mention
      ((equal focus "book_mentions")
       (let* ((key (concat-strings "book_mentions_" arg)) (v (dm-store-get key)))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev (concat-strings "missing:" key)) (set val "unknown")
                    (set resp "I don't have that detail about the book in my symbolic store yet."))
           (begin (set val v) (set ev (concat-strings "store:" key)) (set stance "supported")
                  (set resp (if (equal v "yes")
                                (concat-strings "Yes - the book mentioned " arg ".")
                              (concat-strings "No - the book did not mention " arg ".")))))))
      ;; role: doctor
      ((equal focus "role")
       (let ((rv (dm-store-get "role")))
         (if (equal rv "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev "missing:role") (set val "unknown")
                    (set resp "I don't have a role fact in my symbolic store yet."))
           (if (equal rv arg)
               (begin (set val "yes") (set ev "store:role") (set stance "supported")
                      (set resp "Yes - I am a doctor."))
             (begin (set val "no") (set ev "store:role") (set stance "supported")
                    (set resp (concat-strings "No - I am a " rv ".")))))))
      ;; role: human
      ((equal focus "is_human")
       (let ((v (dm-store-get "is_human")))
         (if (equal v "")
             (begin (set status "abstain") (set move "abstain") (set stance "unsupported")
                    (set ev "missing:is_human") (set val "unknown")
                    (set resp "I don't have an identity fact in my symbolic store yet."))
           (begin (set val v) (set ev "store:is_human") (set stance "supported")
                  (set resp (if (equal v "no")
                                "No - I am a local symbolic assistant program."
                              "Yes - I am a human."))))))
      ;; like / dislike / not like
      ((equal focus "like")
       (cond
         ((equal quant "both")
          (let* ((parts (u-split-char arg 44)) (a (vl-nth parts 0)) (b (vl-nth parts 1))
                 (ay (dm-like-is-yes a)) (by (dm-like-is-yes b)))
            (set ev (concat-strings "store:like_" a ";store:like_" b)) (set stance "supported")
            (cond
              ((and ay by)
               (set val "yes") (set resp (concat-strings "Yes - I like " a " and " b ".")))
              ((and (not ay) (not by))
               (set val "no") (set resp (concat-strings "No - I do not like " a " or " b ".")))
              (ay
               (set val "no") (set resp (concat-strings "No - I like " a ", and I do not like " b ".")))
              (else
               (set val "no") (set resp (concat-strings "No - I do not like " a ", and I like " b "."))))))
         (else
          (let* ((item arg) (ly (dm-like-is-yes item))
                 (truth (if (equal polarity "neg") (not ly) ly)))
            (set val (if truth "yes" "no"))
            (set ev (concat-strings "store:like_" item "=" (if ly "yes" "no")))
            (set stance "supported")
            (cond
              ((and truth (equal polarity "pos"))
               (set resp (concat-strings "Yes - I like " item ".")))
              ((and truth (equal polarity "neg"))
               (set resp (concat-strings "Yes - I do not like " item ".")))
              ((equal polarity "pos")
               (set resp (concat-strings "No - I do not like " item ".")))
              (else
               (set resp (concat-strings "No - I like " item "."))))))))
      (else
       (set status "abstain") (set move "abstain") (set stance "unsupported")
       (set ev "none") (set val "unknown")
       (set resp "I don't have a symbolic answer plan for that request.")))
    (set *dm-last-status* status)
    (dm-plan-payload status act qtype focus pred polarity quant val ev stance move resp)))

(define-function dm-parse-str (s)
  (let* ((p (dm-parse s)))
    (concat-strings "STATUS=" (dm-field p 0)
                    "|ACT=" (dm-field p 1)
                    "|QTYPE=" (dm-field p 2)
                    "|FOCUS=" (dm-field p 3)
                    "|PRED=" (dm-field p 4)
                    "|ARG=" (dm-field p 5)
                    "|POLARITY=" (dm-field p 6)
                    "|QUANT=" (dm-field p 7)
                    "|KEY=" (dm-field p 8)
                    "|EXTRA=" (dm-field p 9))))

(define-function dm-context-str ()
  (concat-strings "turn=" (number->string *dm-turn*)
                  "|active_entity=" *dm-active-entity*
                  "|last_status=" *dm-last-status*
                  "|user_cause=" *dm-user-cause*
                  "|store=" (number->string (list-length *dm-store*))))

(defcmd ":dmload" (args)
  (let ((path (dm-get-opt args 0)))
    (list 'dmload (concat-strings "loaded=" (number->string (dm-load-store path))))))
(defcmd ":dmparse" (args)
  (let ((s (gd-argstr args)))
    (list 'dmparse (dm-parse-str s))))
(defcmd ":dmanswer" (args)
  (let ((s (gd-argstr args)))
    (list 'dmanswer (dm-answer s))))
(defcmd ":dmcontext" (args)
  (list 'dmcontext (dm-context-str)))
(defcmd ":dmstatus" (args)
  (list 'dmstatus (concat-strings "store=" (number->string (list-length *dm-store*))
                                  "|turn=" (number->string *dm-turn*)
                                  "|active_entity=" *dm-active-entity*)))
(defcmd ":dmreset" (args)
  (begin (set *dm-store* ()) (set *dm-active-entity* "") (set *dm-turn* 0)
         (set *dm-last-status* "none") (set *dm-user-cause* "")
         (list 'dmreset "ok")))
(defcmd ":dmcontextreset" (args)
  (begin (set *dm-active-entity* "") (set *dm-turn* 0)
         (set *dm-last-status* "none") (set *dm-user-cause* "")
         (list 'dmcontextreset "ok")))
