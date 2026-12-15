;;; 0499: 폐포 차이 질의로 후보 규칙을 좁힌다. 확률·점수 없이 순수 연역 연산만.
;;; 코퍼스와 후보 3개(j0,j1,j2)는 0498 과 동일. 초기 금지 목록은 **비어 있다**.
(define-function modn (a b) (if (< a b) a (modn (- a b) b)))
(define lcg 12345)
(define ASKED ())
(define-function lcg-next () (set lcg (modn (+ (* lcg 1103) 7919) 10007)) lcg)
(define FALSE-ATOMS ())  ; 편의

(define-function setup0 ()
  (set pv-pairs (list (list "a" "b") (list "b" "c") (list "c" "d") (list "d" "e") (list "e" "f")))
  (set pv-prohibited ())
  (set pv-rules (list pv-base pv-rec)) (set pv-srules ()) (set pv-admitted ())
  (set pv-warrant ()) (set pv-withdrawn ()) (set pv-sguards ()) (set pv-warrant-mode 0) (set ASKED ()) (rebuild))

;;; 지도(oracle): 진짜 grandparent = 2-step 쌍 4개
(define TRUE-GP (list (l-atom 'grandparent (list "a" "c")) (l-atom 'grandparent (list "b" "d"))
                      (l-atom 'grandparent (list "c" "e")) (l-atom 'grandparent (list "d" "f"))))
(define-function oracle (a) (if (mem? a TRUE-GP) 'true 'false))

;;; 후보 3개 (0498 meta-compose 와 같은 규칙)
(define-function cands ()
  (meta-compose 'grandparent (meta-preds (atoms-of (all-facts) ()) ())))
(define-function cand-clos (c)
  (atoms-of (pv-closure-with (all-facts) (l-append pv-rules (list c))) ()))
;;; 질의 대상은 목표 술어(grandparent) 원자로 한정한다. ancestor 같은 기저 술어 원자를 물으면
;;; 모든 후보가 도출하므로 반례 하나에 후보가 전멸한다(0499 D1).
(define-function gp-only (as)
  (l-filter (lambda (x) (equal (l-pred x) 'grandparent)) as))
(define-function union-clos (cs acc)
  (if (not (pair? cs)) acc
      (let ((mine (cand-clos (car cs))))
        (union-clos (cdr cs) (l-append acc (meta-diff (gp-only mine) acc))))))
(define-function others-clos (cs skip acc)
  (if (not (pair? cs)) acc
      (if (equal (car cs) skip) (others-clos (cdr cs) skip acc)
          (others-clos (cdr cs) skip (l-append acc (cand-clos (car cs)))))))
;;; c 만 도출하는 원자들
(define-function unique-atoms (c cs)
  (meta-diff (gp-only (cand-clos c)) (gp-only (others-clos cs c ()))))

;;; 질의 선택
;;; B: 살아있는 후보 중 고유 원자를 가진 첫 후보의 첫 고유 원자 (판별 질의)
(define-function fresh-uniq (c cs)
  (l-filter (lambda (a) (not (mem? a ASKED))) (unique-atoms c cs)))
(define-function pick-B (cs)
  (if (not (pair? cs)) ()
      (let ((u (fresh-uniq (car cs) cs)))
        (if (pair? u) (car u) (pick-B (cdr cs))))))
;;; Bmax: 고유 원자가 가장 많은 후보의 고유 원자(미질의). 판별력이 가장 큰 후보부터.
(define-function pick-Bmax (cs)
  (let ((best (car cs)) (bn (l-len (fresh-uniq (car cs) cs))))
    (list-do c (cdr cs)
      (let ((n (l-len (fresh-uniq c cs))))
        (if (> n bn) (begin (set best c) (set bn n)))))
    (let ((u (fresh-uniq best cs)))
      (if (pair? u) (car u) (pick-B cs)))))
;;; A: 살아있는 후보들의 폐포 합집합에서 무작위
(define-function pick-A (cs)
  (let ((u (union-clos cs ())))
    (if (not (pair? u)) () (l-nth u (modn (lcg-next) (l-len u))))))

;;; 버전공간 갱신: 참 → 그 원자를 도출하지 않는 후보 제거, 거짓 → 도출하는 후보 제거
(define-function restrict (cs a ans both)
  (let ((out ()))
    (list-do c cs
      (let ((d (mem? a (cand-clos c))))
        (set out (if (equal ans 'true) (if (or d (not both)) (l-append out (list c)) out)
                     (if d out (l-append out (list c)))))))
    out))

(define-function qloop (cs pick both n)
  (if (or (<= (l-len cs) 1) (> n 20)) (list (l-len cs) n cs)
      (let ((a (if (equal pick 'B) (pick-B cs) (if (equal pick 'Bmax) (pick-Bmax cs) (pick-A cs)))))
        (if (not (pair? a)) (list (l-len cs) n cs)
            (let ((ans (oracle a)))
              (set ASKED (l-append ASKED (list a)))
              (if (equal ans 'false) (set pv-prohibited (l-append pv-prohibited (list a))))
              (qloop (restrict cs a ans both) pick both (+ n 1)))))))

(define-function final-clos (cs) (if (not (pair? cs)) () (cand-clos (car cs))))
(define-function gpcount (cs)
  (let ((n 0))
    (list-do a (l-filter (lambda (x) (equal (l-pred x) 'grandparent)) (final-clos cs))
      (set n (+ n 1)))
    n))
(define-function overcount (cs)
  (let ((n 0))
    (list-do a (l-filter (lambda (x) (equal (l-pred x) 'grandparent)) (final-clos cs))
      (if (not (mem? a TRUE-GP)) (set n (+ n 1))))
    n))

;;; ---------- 후보 공간 ----------
(setup0)
(define CB (cands))
(emit "Q-CANDS" (l-len CB))
(emit "Q-UNION" (l-len (union-clos CB ())))
(emit "Q-UNIQUE-EACH" (l-map (lambda (c) (l-len (unique-atoms c CB))) CB))
(emit "Q-PROHIBITED0" (l-len pv-prohibited))

;;; ---------- Arm B: 연역 판별 질의 (양답 갱신) ----------
(setup0)
(define RB (qloop (cands) 'B true 0))
(emit "B-ALIVE" (l-nth RB 0))
(emit "B-QUERIES" (l-nth RB 1))
(emit "B-GP" (gpcount (l-nth RB 2)))
(emit "B-OVER" (overcount (l-nth RB 2)))
(emit "B-RULE" (car (l-nth RB 2)))

;;; ---------- Arm B': 판별 질의 (반례만 갱신 = 사용자 원안) ----------
(setup0)
(define RB2 (qloop (cands) 'B false 0))
(emit "B2-ALIVE" (l-nth RB2 0))
(emit "B2-QUERIES" (l-nth RB2 1))
(emit "B2-GP" (gpcount (l-nth RB2 2)))
(emit "B2-OVER" (overcount (l-nth RB2 2)))

;;; ---------- Arm A: 무작위 질의 (양답 갱신), 10 시드 ----------
(define-function run-rand (sd both) (setup0) (set lcg (modn sd 10007)) (qloop (cands) 'A both 0))
(define SEEDS (list 12345 777 4242 99991 31337 555 88 909 6060 1234))
(define-function summarize (both)
  (let ((qs ()) (alive ()) (sum 0) (n 0))
    (list-do sd SEEDS
      (let ((r (run-rand sd both)))
        (set qs (l-append qs (list (l-nth r 1))))
        (set alive (l-append alive (list (l-nth r 0))))
        (set sum (+ sum (l-nth r 1)))
        (set n (+ n 1))))
    (list qs sum n (l-nth alive 0))))
(emit "A-BOTH" (summarize true))
(emit "A-CEONLY" (summarize false))

;;; ---------- 최종 폐포 정밀도 ----------
(setup0)
(define RB (qloop (cands) 'B true 0))
(emit "B-GP-FINAL" (gpcount (l-nth RB 2)))
(emit "B-OVER-FINAL" (overcount (l-nth RB 2)))

;;; ---------- 사전 반례 10개(x-arm) 대비 질의 수 ----------
(emit "X-PREGIVEN" 10)
(setup0)
(define RBmax (qloop (cands) 'Bmax true 0))
(emit "BMAX-BOTH" (list (l-nth RBmax 0) (l-nth RBmax 1) (overcount (l-nth RBmax 2))))
(setup0)
(define RBmax2 (qloop (cands) 'Bmax false 0))
(emit "BMAX-CEONLY" (list (l-nth RBmax2 0) (l-nth RBmax2 1) (overcount (l-nth RBmax2 2))))
