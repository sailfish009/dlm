;;; dlm v0.0890 — restore DM router + rotating realization behind a native
;;; router command (:rtalk); hybrid mode falls back to baseline nc-talk only
;;; on DM unsupported/empty_response, matching v0.0872/0873 route semantics.
(define *rt-fallback* false)

(define-function rt-field (p key)
  (let* ((kp (concat-strings key "="))
         (p2 (if (u-startswith? p kp) (concat-strings "|" p) p))
         (needle (concat-strings "|" kp))
         (pos (u-find-substr p2 needle 0)))
    (if (< pos 0) ""
      (let* ((start (+ pos (string-length needle)))
             (rest (vl-substr p2 start (string-length p2)))
             (bar (u-find-substr rest "|" 0)))
        (if (< bar 0) rest (vl-substr rest 0 bar))))))

(define-function rt-talk (s)
  (let* ((payload (dr-answer s))
         (status (rt-field payload "STATUS"))
         (focus (rt-field payload "FOCUS")))
    (if (and *rt-fallback* (equal status "abstain")
             (or (equal focus "unsupported") (equal focus "empty_response")))
        (nc-talk s)
      (list 'rtalk payload))))

(defcmd ":rtmode" (args)
  (let* ((m (if (pair? args) (car args) "dm")))
    (set *rt-fallback* (equal m "hybrid"))
    (list 'rtmode (if *rt-fallback* "hybrid" "dm"))))
(defcmd ":rtalk" (args)
  (let* ((x (nl-ensure)))
    (rt-talk (gd-argstr args))))
