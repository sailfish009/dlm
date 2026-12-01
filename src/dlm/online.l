;;; online.l — 온라인 통합 루프(0.0297): 스트림 위에서 예외 후보를 국소 재선택.
;;;
;;; 상태: 현재 예외 선택(0 없음, 1 not blocked(x), 2 not blocked(z)).
;;; 갱신: 새 관측을 더한 뒤 3후보 오류를 비교, **엄격히** 나아질 때만 전환(동점 유지).
;;; 측정: 편집 수, drift 후 적응 표본, cert(양 이론 공통 결론) 위반, 순열 20 최종 동일성.

(define *on-edb* ())
(define *on-blocked* ())
(define *on-stream* ())
(define *on-perms* ())
(define *on-probes* ())
(define *on-cert* ())
(define *on-window* 0)

(define-function on-facts ()
  (let ((out ()) (cur *on-edb*))
    (while (pair? cur)
      (set out (cons (l-fact (concat-strings "e" (number->string (l-len out))) (car cur)) out))
      (set cur (cdr cur)))
    (let ((cur *on-blocked*))
      (while (pair? cur)
        (set out (cons (l-fact (concat-strings "b" (car cur)) (l-atom 'blocked (list (car cur)))) out))
        (set cur (cdr cur))))
    out))

(define-function on-rule (exc)
  (let ((base (l-rule (l-atom 'r (list (l-var 'x) (l-var 'z)))
                      (list (l-atom 'e (list (l-var 'x) (l-var 'y)))
                            (l-atom 'e (list (l-var 'y) (l-var 'z)))))))
    (cond ((= exc 0) base)
          ((= exc 1) (l-rule (l-head base) (l-append (l-body base)
                                  (list (list 'not (l-atom 'blocked (list (l-var 'x))))))))
          (else (l-rule (l-head base) (l-append (l-body base)
                              (list (list 'not (l-atom 'blocked (list (l-var 'z)))))))))))

(define-function on-table (exc)
  (let ((c (n-close (on-facts) (list (on-rule exc)) 200000)))
    (if (equal (l-nth c 0) 'unstratified) () (l-nth c 1))))

(define-function on-errors (obs table acc)
  (if (not (pair? obs)) acc
    (let* ((row (car obs)) (atom (car row)) (lab (car (cdr row)))
           (got (if (l-lookup atom table) "yes" "no")))
      (on-errors (cdr obs) table (+ acc (if (equal got lab) 0 1))))))

(define-function on-score (obs exc) (on-errors obs (on-table exc) 0))

;; 동점이면 현재 유지, 아니면 더 낮은 인덱스
(define-function on-best (obs cur)
  (let* ((e0 (on-score obs 0)) (e1 (on-score obs 1)) (e2 (on-score obs 2))
         (best cur) (be (on-score obs cur)))
    (if (< e0 be) (begin (set best 0) (set be e0)))
    (if (< e1 be) (begin (set best 1) (set be e1)))
    (if (< e2 be) (begin (set best 2) (set be e2)))
    (list best be)))

(define-function on-lastn (xs n)
  (if (or (= n 0) (>= n (l-len xs))) xs
    (let ((skip (- (l-len xs) n)) (cur xs))
      (while (> skip 0) (set cur (cdr cur)) (set skip (- skip 1)))
      cur)))

(define-function on-step (obs cur edits phase adapt i)
  (let* ((w (if (= *on-window* 0) obs (on-lastn obs *on-window*)))
         (b (on-best w cur))
         (nb (car b)) (ne (car (cdr b))) (ce (on-score w cur)))
    (if (and (not (= nb cur)) (< ne ce))
      (list nb (+ edits 1) (if (and (= phase 2) (= nb 0) (= adapt 0)) (+ i 1) adapt))
      (list cur edits (if (and (= phase 2) (= cur 0) (= adapt 0)) (+ i 1) adapt)))))

;; 스트림 실행: seen 누적, 각 관측 후 1회 재선택
(define-function on-run (stream cur seen edits adapt i)
  (if (not (pair? stream)) (list cur seen edits adapt)
    (let* ((row (car stream))
           (seen2 (l-append seen (list row)))
           (ph (if (> (l-len row) 2) (l-nth row 2) 1))
           (r (on-step seen2 cur edits ph adapt i))
           (c2 (car r)) (e2 (car (cdr r))) (a2 (car (cdr (cdr r)))))
      (on-run (cdr stream) c2 seen2 e2 a2 (+ i 1)))))

(define-function on-init-run (stream) (on-run stream 1 () 0 0 0))

;; 순열마다 최종 선택 + probe 일치
(define-function on-probe-ok (probes table)
  (- (l-len probes) (on-errors probes table 0)))
(define-function on-errors-pos (atoms table acc)
  (if (not (pair? atoms)) acc
    (on-errors-pos (cdr atoms) table (+ acc (if (l-lookup (car atoms) table) 0 1)))))
(define-function on-cert-viol (cert table) (on-errors-pos cert table 0))

(define-function on-perm-run (perms acc)
  (if (not (pair? perms)) acc
    (let* ((r (on-init-run (car perms))) (cur (car r)))
      (on-perm-run (cdr perms) (l-append acc (list cur))))))

(define-function on-distinct (xs acc)
  (if (not (pair? xs)) acc
    (if (l-member? (car xs) acc) (on-distinct (cdr xs) acc)
      (on-distinct (cdr xs) (l-append acc (list (car xs)))))))
