;;; dlm v0.0896 — web-dialogue learning fallback route:
;;; try DM/proof experience route; on unsupported/empty abstain consult native
;;; dialogue_policy index learned from web-fetched Turing-related QA pairs;
;;; fall back to nc-talk if hybrid mode and still uncovered.
(define-function wl-web-response (s)
  (let* ((r (dlp-ask s)) (parts (u-split-char r 124)))
    (if (and (>= (list-length parts) 4) (equal (car parts) "matched"))
        (u-join (u-drop parts 3) "|")
      "")))

(define-function wl-talk (s)
  (let* ((payload (xp-dm-answer s))
         (status (rt-field payload "STATUS"))
         (focus (rt-field payload "FOCUS")))
    (if (and (equal status "abstain")
             (or (equal focus "unsupported") (equal focus "empty_response")))
        (let* ((web (wl-web-response s)))
          (cond
            ((not (equal web ""))
             (list 'rtalk (concat-strings "STATUS=ok|FOCUS=web_learned|RESPONSE=" web
                                          "|EVIDENCE=web:dlp")))
            (*rt-fallback* (nc-talk s))
            (else (list 'rtalk payload))))
      (list 'rtalk payload))))

(defcmd ":wrtalk" (args)
  (let* ((x (nl-ensure)))
    (wl-talk (gd-argstr args))))
(defcmd ":rtalk" (args)
  (let* ((x (nl-ensure)))
    (wl-talk (gd-argstr args))))
