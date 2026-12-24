;;; Independent fresh-Maru held-out oracle for generated sc-marker-val.
(define SC-CASES
  (list
    (list "topic-acid" "@@WD-TOPIC acid@@" "WD-TOPIC")
    (list "sources-two" "@@WD-SOURCES Water,France@@" "WD-SOURCES")
    (list "cmd-value" "@@CMD (wdcollect mode 1 picks 4)@@" "CMD")
    (list "answer-space" "@@WD-ANSWER water is in atoms.@@" "WD-ANSWER")
    (list "leading-text" "prefix @@WD-FACTS 2@@" "WD-FACTS")
    (list "empty-value" "@@WD-SOURCES @@" "WD-SOURCES")
    (list "absent-tag" "@@WD-FACTS 2@@" "WD-TOPIC")
    (list "malformed-no-close" "@@WD-FACTS 2" "WD-FACTS")
    (list "no-marker" "WD-FACTS 2" "WD-FACTS")
    (list "other-tag-prefix" "@@WD-FACTS 2@@" "WD-FACTS-OTHER")))
(define-function sc-oracle-loop (cur)
  (if (not (pair? cur)) true
      (let* ((c (car cur))
             (name (l-nth c 0)) (line (l-nth c 1)) (tag (l-nth c 2))
             (val (sc-marker-val line tag)))
        (emit "SC-CASE" (concat-strings name "|" val))
        (sc-oracle-loop (cdr cur)))))
(sc-oracle-loop SC-CASES)
(emit "SC-ORACLE-DONE" 'true)
