;;; dlm v0.0908 — clean web corpus exact-span citation for natural dialogue (no authored response templates).
(define-function wccite-find (h)
  (let* ((pref (vl-substr h 0 3))
         (path (concat-strings *wc-dir* "/span_shards/shard_" pref ".tsv"))
         (lines (wc-read-lines path)))
    (wc-find-field lines 0 h)))

(defcmd ":wccite" (args)
  (let* ((h (car args)) (r (wccite-find h)))
    (if (not (pair? r))
        (list 'wccite (concat-strings "abstain|span_sha=" h))
      (list 'wccite (concat-strings "ok|span_sha=" h "|pageid=" (vl-nth r 1)
        "|page=" (vl-nth r 2) "|page_url=" (vl-nth r 3) "|text=" (vl-nth r 4)
        "|source=web:corpus")))))
