;;; dlm_v0.0877 — KLEE-inspired staged Must/May/None + must/may referent set
;;; Wraps frozen di-answer; explicit context referents can force MAY clarification.
(define *st-refs* ())

(define-function st-reset-refs () (set *st-refs* ()))

(define-function st-refadd (id sort)
  (push *st-refs* (list id sort)))

(define-function st-book-count ()
  (let ((cur *st-refs*) (n 0))
    (while (pair? cur)
      (if (equal (car (cdr (car cur))) "book") (set n (+ n 1)) ())
      (set cur (cdr cur)))
    n))

(define-function st-stage (payload)
  (cond
    ((u-contains? payload "STATUS=ok") "MUST")
    ((u-contains? payload "STATUS=clarify") "MAY")
    ((u-contains? payload "STATUS=abstain") "NONE")
    (else "NONE")))

(define-function st-clarify-payload ()
  (concat-strings "STATUS=clarify|ACT=question|QTYPE=boolean|FOCUS=ambiguous_ref"
                  "|PRED=mention|POLARITY=pos|QUANT=none|VALUE=unresolved"
                  "|EVIDENCE=none|STANCE=underspecified|MOVE=clarify"
                  "|RESPONSE=Which book do you mean? Could you clarify?"))

(define-function st-answer (s)
  (let* ((toks (u-words (u-norm s)))
         (bookn (st-book-count))
         (hasit (dm-has toks "it")))
    (if (and hasit (> bookn 1))
        (concat-strings "STAGE=MAY|" (st-clarify-payload))
      (begin
        (when (and hasit (equal bookn 1))
          (set *dm-active-entity* "book"))
        (let* ((payload (di-answer s))
               (stage (st-stage payload)))
          (concat-strings "STAGE=" stage "|" payload))))))

(defcmd ":streset" (args) (begin (st-reset-refs) (list 'streset "ok")))
(defcmd ":refclear" (args) (begin (st-reset-refs) (list 'refclear "ok")))
(defcmd ":refadd" (args)
  (let ((id (dm-get-opt args 0)) (sort (dm-get-opt args 1)))
    (st-refadd id sort)
    (list 'refadd (concat-strings "added|" id "|" sort))))
(defcmd ":reflist" (args)
  (list 'reflist (concat-strings "refs=" (number->string (list-length *st-refs*))
                                 "|books=" (number->string (st-book-count)))))
(defcmd ":stagedanswer" (args)
  (let ((s (gd-argstr args)))
    (list 'stagedanswer (st-answer s))))
