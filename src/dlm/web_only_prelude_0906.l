;;; dlm v0.0906 clean runtime prelude: generic nth helper only.
(define-function sc-nth (xs n)
  (let ((cur xs) (i n))
    (while (and (pair? cur) (> i 0)) (set cur (cdr cur)) (set i (- i 1)))
    (if (pair? cur) (car cur) "")))
;;; Upstream dialogue_policy.l references this web-record global in :dlplearn;
;;; clean runtime leaves it empty so :dlplearn cannot inject authored records.
(define *wb-records* ())
(define *dl-quit* 0)
