;;; dlm v0.0895 — native compound decomposition wrapper for controlled tasks:
;;; split on ", and " into two subquestions, answer both through xp-dm-answer,
;;; return combined natural response; falls back to xp-talk when no delimiter.
(define-function cr-split (s)
  (let* ((pos (u-find-substr s ", and " 0)))
    (if (< pos 0) ()
      (list (u-trim (vl-substr s 0 pos))
            (u-trim (vl-substr s (+ pos 6) (string-length s)))))))

(defcmd ":ctalk" (args)
  (let* ((x (nl-ensure)) (s (gd-argstr args)) (parts (cr-split s)))
    (if (not (pair? parts))
        (xp-talk s)
      (let* ((pa (xp-dm-answer (car parts)))
             (pb (xp-dm-answer (cadr parts)))
             (ra (rt-field pa "RESPONSE"))
             (rb (rt-field pb "RESPONSE")))
        (list 'rtalk (concat-strings "STATUS=ok|FOCUS=compound|RESPONSE=" ra " " rb))))))
