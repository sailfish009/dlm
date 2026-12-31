;;; dlm v0.0910 — clean MNIST web-code memory module (lexical prompt retrieval, provenance, abstain).
;;; Reads host-derived, auto-extracted verbatim Python programs from public MNIST web sources.
;;; No authored code, templates, fallbacks, or S1 records; execution/proof authority is external.
(define *mc-dir* "")
(define *mc-manifest* ())
(define *mc-index* ())

(define-function mc-hex-digit (d)
  (if (< d 10) (vl-char->string (+ 48 d)) (vl-char->string (+ 87 d))))

(define-function mc-sha256-hex (s)
  (let* ((n (string-length s)) (b (memory-block (+ n 16))) (i 0) (out "") (j 0))
    (string-do c s (set-memory-block/at b i c) (set i (+ i 1)))
    (while (< j 32)
      (let* ((v (mb-bsha-byte b n j)) (hi (/ v 16)) (lo (- v (* hi 16))))
        (set out (concat-strings out (mc-hex-digit hi) (mc-hex-digit lo))))
      (set j (+ j 1)))
    out))

(define-function mc-parse-kv (path)
  (let* ((text (vl-read-file path)) (lines (u-lines text)) (rows ()))
    (each line lines
      (let* ((t (u-trim line)))
        (when (> (string-length t) 0)
          (let* ((p (u-split-char t 9)))
            (when (>= (list-length p) 2)
              (push rows (list (u-trim (vl-nth p 0)) (u-trim (vl-nth p 1)))))))))
    (list-reverse rows)))

(define-function mc-mget (k rows)
  (let* ((hit ""))
    (each r rows (when (equal k (vl-nth r 0)) (set hit (vl-nth r 1))))
    hit))

(define-function mc-read-lines (path)
  (let* ((text (vl-read-file path)) (lines (u-lines text)) (out ()))
    (each line lines
      (let* ((t (u-trim line)))
        (when (> (string-length t) 0) (push out t))))
    (list-reverse out)))

(define-function mc-split-line (line) (map u-trim (u-split-char line 9)))

(define-function mc-load-index (dir)
  (let* ((path (concat-strings dir "/programs/index.tsv"))
         (lines (mc-read-lines path)) (rows ()))
    (each line lines
      (let* ((f (mc-split-line line)))
        (when (>= (list-length f) 10) (push rows f))))
    (list-reverse rows)))

(defcmd ":mcverify" (args)
  (let* ((dir (car args)) (manifest (car (cdr args))))
    (let* ((exp_m (car (cdr (cdr args))))
           (exp_s (car (cdr (cdr (cdr args)))))
           (exp_c (car (cdr (cdr (cdr (cdr args))))))
           (exp_p (car (cdr (cdr (cdr (cdr (cdr args)))))))
           (exp_pg (car (cdr (cdr (cdr (cdr (cdr (cdr args)))))))))
      (let* ((rows (mc-parse-kv manifest))
             (mh (mc-sha256-hex (vl-read-file manifest)))
             (sh (mc-sha256-hex (vl-read-file (concat-strings dir "/schema.json"))))
             (ih (mc-sha256-hex (vl-read-file (concat-strings dir "/programs/index.tsv"))))
             (totalp (mc-mget "total_programs" rows))
             (pages (mc-mget "total_pages" rows))
             (corp (mc-mget "corpus_sha256" rows))
             (mansha (mc-mget "source_manifest_sha256" rows))
             (idxsha (mc-mget "index_sha256" rows))
             (ok (and (equal mh exp_m) (equal sh exp_s) (equal corp exp_c)
                      (equal totalp exp_p) (equal pages exp_pg)
                      (equal idxsha ih))))
        (list 'mcverify (concat-strings (if ok "ok" "fail")
          "|programs=" totalp "|pages=" pages "|corpus_sha=" corp
          "|manifest_sha=" mh "|schema_sha=" sh "|index_sha=" ih
          "|source_manifest_sha=" mansha
          "|manifest_match=" (if (equal mh exp_m) "1" "0")
          "|schema_match=" (if (equal sh exp_s) "1" "0")
          "|corpus_match=" (if (equal corp exp_c) "1" "0")))))))

(defcmd ":mcload" (args)
  (let* ((dir (car args)) (manifest (car (cdr args))) (rows (mc-parse-kv manifest)))
    (set *mc-dir* dir) (set *mc-manifest* rows)
    (set *mc-index* (mc-load-index dir))
    (list 'mcload (concat-strings "programs=" (mc-mget "total_programs" rows)
      "|pages=" (mc-mget "total_pages" rows)
      "|loaded=" (number->string (list-length *mc-index*))
      "|corpus_sha=" (mc-mget "corpus_sha256" rows)))))

(defcmd ":mcstatus" (args)
  (list 'mcstatus (concat-strings "programs=" (mc-mget "total_programs" *mc-manifest*)
    "|pages=" (mc-mget "total_pages" *mc-manifest*)
    "|loaded=" (number->string (list-length *mc-index*))
    "|corpus_sha=" (mc-mget "corpus_sha256" *mc-manifest*))))

(define-function mc-row-by-id (pid rows)
  (let* ((hit ()))
    (each r rows (when (and (not (pair? hit)) (equal pid (vl-nth r 0))) (set hit r)))
    hit))

(define-function mc-hits (qwords toklist)
  (let* ((out ()))
    (each q qwords
      (when (u-in? q toklist) (push out q)))
    (list-reverse out)))

(define-function mc-token-file (dir pid)
  (mc-read-lines (concat-strings dir "/programs/" pid ".tokens")))

(defcmd ":mcask" (args)
  (let* ((prompt (u-join args " ")) (qwords (u-unique (u-words (u-norm prompt))))
         (best ()) (best-score 0) (best-hits ""))
    (each r *mc-index*
      (let* ((pid (vl-nth r 0))
             (title (vl-nth r 1))
             (url (vl-nth r 2))
             (code_sha (vl-nth r 4))
             (rsha (vl-nth r 9))
             (toks (mc-token-file *mc-dir* pid))
             (hits (mc-hits qwords toks))
             (score (list-length hits)))
        (when (> score best-score)
          (set best r) (set best-score score)
          (set best-hits (u-join hits " ")))))
    (if (or (not (pair? best)) (<= best-score 0))
        (list 'mcask (concat-strings "abstain|reason=no_web_program_match|loaded="
          (number->string (list-length *mc-index*)) "|query=" prompt))
      (list 'mcask (concat-strings "ok|program_id=" (vl-nth best 0)
        "|score=" (number->string best-score)
        "|title=" (vl-nth best 1)
        "|source_url=" (vl-nth best 2)
        "|license=" (vl-nth best 3)
        "|code_sha256=" (vl-nth best 4)
        "|record_sha256=" (vl-nth best 9)
        "|hits=" best-hits
        "|route=web_code_memory")))))

(defcmd ":mccode" (args)
  (let* ((pid (car args)) (r (mc-row-by-id pid *mc-index*)))
    (if (not (pair? r))
        (list 'mccode (concat-strings "abstain|program_id=" pid "|reason=missing_program"))
      (let* ((b64 (u-trim (vl-read-file (concat-strings *mc-dir* "/programs/" pid ".b64"))))
             (sha (mc-sha256-hex (vl-read-file (concat-strings *mc-dir* "/programs/" pid ".py")))))
        (list 'mccode (concat-strings "ok|program_id=" pid
          "|title=" (vl-nth r 1) "|source_url=" (vl-nth r 2)
          "|code_sha256=" sha "|record_sha256=" (vl-nth r 9)
          "|code_b64=" b64))))))
