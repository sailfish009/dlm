;;; dlm_v0.0873 — realization/abstention style layer over frozen DM-IR/induction
;;; Only rewrites RESPONSE for STATUS=abstain payloads; plan fields stay intact.
(define *dr-style* "verbose")
(define *dr-count* 0)

(define-function dr-allowed (s)
  (u-in? s '("verbose" "natural" "concise" "rotating")))

(define-function dr-field (payload key)
  (let* ((needle (concat-strings "|" key "="))
         (pos (u-find-substr payload needle 0)))
    (if (< pos 0) ""
      (let* ((start (+ pos (string-length needle)))
             (rest (vl-substr payload start (string-length payload)))
             (bar (u-find-substr rest "|" 0)))
        (if (< bar 0) rest (vl-substr rest 0 bar))))))

(define-function dr-pick (idx items)
  (let* ((n (list-length items))
         (i (- idx (* (/ idx n) n))))
    (vl-nth items i)))

(define-function dr-texts (focus key)
  (cond
    ((equal focus "qualified_book")
     (list "I only have facts about the book about ocean life, so I can't answer about another book yet."
           "My symbolic memory only covers the ocean-life book, so I can't answer that book question yet."
           "I don't have a symbolic entry for that book yet, so I can't answer it."))
    ((equal focus "empty_response")
     (list "I couldn't parse that into a structured statement yet."
           "I don't have a symbolic reading of that statement yet."
           "That statement is outside my current symbolic forms, so I can't process it yet."))
    ((equal focus "unsupported")
     (list "I don't have a symbolic answer for that yet."
           "That question is outside what my symbolic memory covers so far."
           "I can't answer that yet; it isn't in my symbolic store."))
    ((u-startswith? key "missing:")
     (list "I don't have that fact in my symbolic memory yet."
           "That fact isn't in my symbolic store yet."
           "My symbolic memory doesn't cover that yet."))
    (else
     (list "I can't answer that from my symbolic store yet."
           "I don't have a symbolic answer plan for that yet."
           "That is outside my current symbolic coverage."))))

(define-function dr-concise (focus key)
  (cond
    ((equal focus "qualified_book") "I only know the ocean-life book; I can't answer about another book yet.")
    ((equal focus "empty_response") "I didn't parse that as a symbolic statement yet.")
    ((equal focus "unsupported") "I can't answer that yet.")
    ((u-startswith? key "missing:") "I don't have that fact yet.")
    (else "I can't answer that yet.")))

(define-function dr-replace (payload resp)
  (let ((pos (u-find-substr payload "|RESPONSE=" 0)))
    (if (< pos 0) payload
      (concat-strings (vl-substr payload 0 pos) "|RESPONSE=" resp))))

(define-function dr-answer (s)
  (let* ((payload (di-answer s))
         (abstain? (u-contains? payload "STATUS=abstain")))
    (if (not abstain?)
        payload
      (if (equal *dr-style* "verbose")
          payload
        (let* ((focus (dr-field payload "FOCUS"))
               (key (dr-field payload "EVIDENCE"))
               (texts (dr-texts focus key))
               (resp (if (equal *dr-style* "concise")
                         (dr-concise focus key)
                       (dr-pick (if (equal *dr-style* "rotating") *dr-count* 0) texts))))
          (when (equal *dr-style* "rotating")
            (set *dr-count* (+ *dr-count* 1)))
          (dr-replace payload resp))))))

(defcmd ":drset" (args)
  (let ((s (dm-get-opt args 0)))
    (if (not (dr-allowed s))
        (list 'drset (concat-strings "rejected|unknown_style|" s))
      (begin (set *dr-style* s) (list 'drset (concat-strings "style=" s))))))
(defcmd ":drreset" (args)
  (begin (set *dr-style* "verbose") (set *dr-count* 0) (list 'drreset "ok")))
(defcmd ":drstatus" (args)
  (list 'drstatus (concat-strings "style=" *dr-style* "|count=" (number->string *dr-count*))))
(defcmd ":dranswer" (args)
  (let ((s (gd-argstr args)))
    (list 'dranswer (dr-answer s))))
