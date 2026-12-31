;;; dlm v0.0907 — clean web corpus sentence/instruction retrieval (no authored answers/templates).
;;; Reads host-derived, auto-generated corpus shards: cloze masked-context -> target,
;;; span_sha -> page/title, page_title_sha -> spans for target-word quote.
(define *wc-dir* "")
(define *wc-manifest* ())

(define-function wc-hex-digit (d)
  (if (< d 10) (vl-char->string (+ 48 d)) (vl-char->string (+ 87 d))))

(define-function wc-sha256-hex (s)
  (let* ((n (string-length s)) (b (memory-block (+ n 16))) (i 0) (out "") (j 0))
    (string-do c s (set-memory-block/at b i c) (set i (+ i 1)))
    (while (< j 32)
      (let* ((v (mb-bsha-byte b n j)) (hi (/ v 16)) (lo (- v (* hi 16))))
        (set out (concat-strings out (wc-hex-digit hi) (wc-hex-digit lo))))
      (set j (+ j 1)))
    out))

(define-function wc-parse-manifest (path)
  (let* ((text (vl-read-file path)) (lines (u-lines text)) (rows ()))
    (each line lines
      (let* ((t (u-trim line)))
        (when (> (string-length t) 0)
          (let* ((p (u-split-char t 9)))
            (when (>= (list-length p) 2)
              (push rows (list (u-trim (vl-nth p 0)) (u-trim (vl-nth p 1)))))))))
    rows))

(define-function wc-mget (k rows)
  (let* ((hit ""))
    (each r rows (when (equal k (vl-nth r 0)) (set hit (vl-nth r 1))))
    hit))

(define-function wc-load (dir manifest)
  (let* ((rows (wc-parse-manifest manifest)))
    (set *wc-dir* dir) (set *wc-manifest* rows)
    rows))

(define-function wc-read-lines (path)
  (let* ((text (vl-read-file path)) (lines (u-lines text)) (out ()))
    (each line lines
      (let* ((t (u-trim line)))
        (when (> (string-length t) 0) (push out t))))
    (list-reverse out)))

(define-function wc-split-line (line)
  (map u-trim (u-split-char line 9)))

(define-function wc-find-field (lines col val)
  (let* ((hit ()))
    (each line lines
      (when (not (pair? hit))
        (let* ((f (wc-split-line line)))
          (when (and (>= (list-length f) (+ col 1)) (equal val (vl-nth f col)))
            (set hit f)))))
    hit))

(define-function wc-token-in? (text target)
  (u-in? (u-norm target) (u-words (u-norm text))))

(defcmd ":wcload" (args)
  (let* ((dir (car args)) (manifest (car (cdr args))) (rows (wc-load dir manifest)))
    (list 'wcload (concat-strings "pages=" (wc-mget "pages" rows)
                                  "|spans=" (wc-mget "spans" rows)
                                  "|cloze_entries=" (wc-mget "cloze_entries" rows)))))

(defcmd ":wcstatus" (args)
  (list 'wcstatus (concat-strings "pages=" (wc-mget "pages" *wc-manifest*)
                                  "|spans=" (wc-mget "spans" *wc-manifest*)
                                  "|cloze_entries=" (wc-mget "cloze_entries" *wc-manifest*)
                                  "|corpus_sha=" (wc-mget "corpus_sha" *wc-manifest*))))

(defcmd ":wcverify" (args)
  (let* ((dir (car args)) (manifest (car (cdr args))) (exp (car (cdr (cdr args))))
         (rows (wc-load dir manifest))
         (pages (wc-mget "pages" rows)) (spans (wc-mget "spans" rows))
         (entries (wc-mget "cloze_entries" rows)) (csha (wc-mget "corpus_sha" rows))
         (ok (and (equal pages "191") (equal spans "6595") (equal csha exp) (> (u-nat? entries) 0))))
    (list 'wcverify (concat-strings (if ok "ok" "fail")
      "|pages=" pages "|spans=" spans "|cloze_entries=" entries
      "|corpus_sha=" csha "|corpus_match=" (if (equal csha exp) "1" "0")))))

(defcmd ":wccloze" (args)
  (let* ((h (car args)) (pref (vl-substr h 0 3))
         (path (concat-strings *wc-dir* "/cloze_shards/shard_" pref ".tsv"))
         (lines (wc-read-lines path)) (r (wc-find-field lines 0 h)))
    (if (not (pair? r))
        (list 'wccloze (concat-strings "abstain|masked_sha=" h))
      (list 'wccloze (concat-strings "ok|masked_sha=" h "|target=" (vl-nth r 1)
        "|pageid=" (vl-nth r 2) "|page=" (vl-nth r 3) "|page_url=" (vl-nth r 4)
        "|span_sha=" (vl-nth r 5) "|source=web:corpus")))))

(defcmd ":wcpage" (args)
  (let* ((h (car args)) (pref (vl-substr h 0 3))
         (path (concat-strings *wc-dir* "/span_shards/shard_" pref ".tsv"))
         (lines (wc-read-lines path)) (r (wc-find-field lines 0 h)))
    (if (not (pair? r))
        (list 'wcpage (concat-strings "abstain|span_sha=" h))
      (list 'wcpage (concat-strings "ok|span_sha=" h "|pageid=" (vl-nth r 1)
        "|page=" (vl-nth r 2) "|page_url=" (vl-nth r 3) "|source=web:corpus")))))

(defcmd ":wcquote" (args)
  (let* ((th (car args)) (target (u-join (cdr args) " "))
         (path (concat-strings *wc-dir* "/page_shards/page_" th ".tsv"))
         (lines (wc-read-lines path)) (hit ()))
    (each line lines
      (when (not (pair? hit))
        (let* ((f (wc-split-line line)))
          (when (and (>= (list-length f) 5) (wc-token-in? (vl-nth f 4) target))
            (set hit f)))))
    (if (not (pair? hit))
        (list 'wcquote (concat-strings "abstain|title_sha=" th "|target=" target))
      (list 'wcquote (concat-strings "ok|title_sha=" th "|target=" target
        "|pageid=" (vl-nth hit 0) "|page=" (vl-nth hit 1) "|page_url=" (vl-nth hit 2)
        "|span_sha=" (vl-nth hit 3) "|text=" (vl-nth hit 4) "|source=web:corpus")))))
