;;; dlm v0.0906 clean web-only runtime: generic emitter/REPL + strict web-only router.
;;; No authored persona, knowledge, natural-language templates, or fallback lines.
(define-function emit (tag val) (print "@@" tag " " val "@@" "\n"))

(define-function wor-talk (s)
  (let* ((r (dlp-ask s)) (parts (u-split-char r 124)))
    (if (and (>= (list-length parts) 4) (equal (car parts) "matched"))
        (let* ((resp (u-join (u-drop parts 3) "|")))
          (list 'rtalk (concat-strings "STATUS=ok|FOCUS=web_learned|RESPONSE=" resp
                                       "|EVIDENCE=web:dlp|route=web_learned")))
      (list 'rtalk "STATUS=abstain|FOCUS=unsupported|RESPONSE=|route=abstain"))))

(defcmd ":rtalk" (args) (wor-talk (u-join args " ")))
(defcmd ":dlpstatus" (args) (dlp-status))
(defcmd ":dlpask" (args) (list 'dlpask (dlp-ask (u-join args " "))))
(defcmd ":dlpload" (args)
  (let* ((path (sc-nth args 0)) (maxn (if (> (list-length args) 1) (u-nat? (sc-nth args 1)) 1000)))
    (list 'dlpload (number->string (dlp-load-tsv path maxn)))))
(defcmd ":quit" (args) (list 'quit 1))

(define-function dl-dispatch (line)
  (let* ((toks (u-sexpr-tokens line)))
    (if (not (pair? toks)) ()
      (let* ((name (car toks)) (rest (cdr toks))
             (hit (some [equal (car _) name] *dl-commands*)))
        (if hit
            (let* ((res ((cadr hit) rest)))
              (emit "CMD" res)
              res)
          (let* ((res (list 'unknown name))) (emit "CMD" res) res))))))

(define-function dl-repl-loop ()
  (let* ((fd (file-open "/dev/stdin" "r"))
         (b 0) (done false) (line ()) (n 0))
    (while (and (not done) (= *dl-quit* 0))
      (set b (file-read-byte fd))
      (cond
        ((equal b ())
         (when (pair? line)
           (dl-dispatch (vl-chars->string (list-reverse line)))
           (set n (+ n 1)))
         (set done true))
        ((= b 10)
         (when (pair? line)
           (dl-dispatch (vl-chars->string (list-reverse line)))
           (set n (+ n 1)))
         (set line ()))
        (else (push line b))))
    (list 'repl n)))

(define-function dlm-repl () (dl-repl-loop))
