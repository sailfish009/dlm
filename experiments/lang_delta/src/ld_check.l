;;; ld_check.l — 0409 B 산출물의 Maru 독립 오라클 (전역 상태 + while 관용구).
;;; 입력: delta.c --emit 이 만든 (define ld-state (list '(AX ...) '(OBS ...) '(CLAIM ...) '(RCP ...) '(LEDGER ...)))
;;; 재계산:
;;;   1) 수정 후 상태에서 O- 가 유도되지 않는다
;;;   2) RCP == {수정 전 유도 ∧ 수정 후 비유도} 인 원자 집합, 각 1회(중복 금지, 근거 없는 영수증 금지)
;;;   3) LEDGER 의 receipts/unsound 가 재계산과 일치
;;; 변이 2종(영수증 1건 누락/1건 중복)은 FAIL 해야 한다(오라클 비공허성).
(define ld-member)
(define ld-map-first)
(define ld-count-missing)
(define ld-count-guarded)
(define ld-seed)
(define ld-count-preserved)
(define ld-obs-after)
(define-function ld-nth (l k) (while (> k 0) (set l (cdr l)) (set k (- k 1))) (car l))
(define-function ld-len (l) (let ((c l) (n 0)) (while (pair? c) (set n (+ n 1)) (set c (cdr c))) n))
(define-function ld-member (x l) (if (pair? l) (if (= x (car l)) 1 (ld-member x (cdr l))) 0))
(define-function ld-cls (x) (- x (* 3 (/ x 3))))
(define-function ld-atom-x (a) (let ((q (/ a 5))) (- q (* 5 (/ q 5)))))
(define-function ld-atom-pred (a) (/ a 25))

(define ld-rules ())
(define ld-facts ())
(define ld-known ())
(define ld-changed 1)

(define-function ld-add (h)
  (if (= 1 (ld-member h ld-known)) 0
    (begin (set ld-known (cons h ld-known)) (set ld-changed 1))))

;; 한 상태에서의 폐포: ld-rules 를 읽고 ld-known 을 채운다
(define-function ld-seed (fs)
  (if (pair? fs) (begin (ld-add (ld-nth (car fs) 1)) (ld-seed (cdr fs))) 0))

(define-function ld-close ()
  (set ld-known ())
  (ld-seed ld-facts)
  (set ld-changed 1)
  (while (= ld-changed 1)
    (set ld-changed 0)
    (let ((rs ld-rules))
      (while (pair? rs)
        (let ((r (car rs)))
          (let ((h (ld-nth r 2)) (b (ld-nth r 3)) (g (ld-nth r 4)) (st (ld-nth r 5)))
            ;; Maru 에서 정수 0 은 참이다(실측). 조건식 결과를 변수로 받아 (= 1 ..) 로만 분기한다.
            (let ((active (if (= st 0) 1 0)) (knownb (ld-member b ld-known)))
              (if (= 1 active)
                  (if (= 1 knownb)
                      (if (= g 1)
                          (if (= 0 (ld-cls (ld-atom-x b))) 0 (ld-add h))
                          (ld-add h))
                      0)
                  0))))
        (set rs (cdr rs))))))

(define-function ld-derivable? (rules atom)
  (set ld-rules rules)
  (ld-close)
  (ld-member atom ld-known))

;; 원 상태(모든 가드 0, 철회 0)로 복원한 규칙 목록
(define-function ld-unrevised (rs out)
  (if (pair? rs)
      (let ((r (car rs)))
        (ld-unrevised (cdr rs) (cons (list 'AX (ld-nth r 1) (ld-nth r 2) (ld-nth r 3) 0 0) out)))
    out))

(define-function ld-filter (lines k)
  (if (pair? lines)
      (if (equal (car (car lines)) k) (cons (car lines) (ld-filter (cdr lines) k)) (ld-filter (cdr lines) k))
    ()))

(define-function ld-count-guarded (rs n)
  (if (pair? rs) (ld-count-guarded (cdr rs) (if (= 1 (ld-nth (car rs) 4)) (+ n 1) n)) n))

;; 보존 수는 C 가 방출한 필드를 믿지 않고 pre/rules 폐포를 다시 계산한다
(define-function ld-count-preserved (cs pre rules n)
  (if (pair? cs)
      (let ((a (ld-nth (car cs) 1)))
        (ld-count-preserved (cdr cs) pre rules
          (if (and (= 1 (ld-derivable? pre a)) (= 1 (ld-derivable? rules a))) (+ n 1) n)))
    n))

(define-function ld-obs-after (obsL) (if (pair? obsL) (ld-nth (car obsL) 3) -1))

(define-function ld-main ()
  (set ld-facts (ld-filter ld-state 'FACT))
  (let ((rules (ld-filter ld-state 'AX))
        (obsL (ld-filter ld-state 'OBS))
        (claims (ld-filter ld-state 'CLAIM))
        (rcp (ld-filter ld-state 'RCP))
        (ledL (ld-filter ld-state 'LEDGER)))
    (let ((pre (ld-unrevised rules ()))
          (lost ()) (dup 0) (bad 0) (unsound 0) (nrcp (ld-len rcp))
          (off 0) (lr 0) (lu 0))
      (if (pair? ledL)
          (begin (set lr (ld-nth (car ledL) 3)) (set lu (ld-nth (car ledL) 4)))
        0)
      ;; 관측
      (if (pair? obsL)
          (begin
            (set off (ld-nth (car obsL) 1))
            (set unsound (ld-derivable? rules off))
            (if (= 1 (ld-derivable? pre off)) (set lost (cons off lost)) 0))
        0)
      ;; 주장
      (let ((cs claims))
        (while (pair? cs)
          (let ((a (ld-nth (car cs) 1)))
            (if (= 1 (ld-derivable? pre a))
                (if (= 0 (ld-derivable? rules a)) (set lost (cons a lost)) 0)
                0))
          (set cs (cdr cs))))
      ;; 영수증 집합 동등성
      (let ((rs rcp))
        (while (pair? rs)
          (let ((a (ld-nth (car rs) 1)) (rest (cdr rs)))
            (if (= 1 (ld-member a (ld-map-first rest))) (set dup (+ dup 1)) 0)
            (if (= 0 (ld-member a lost)) (set bad (+ bad 1)) 0))
          (set rs (cdr rs))))
      (let ((missing (ld-count-missing lost rcp 0))
            (rtouched (ld-count-guarded rules 0))
            (rpres (ld-count-preserved claims pre rules 0))
            (ledt (if (pair? ledL) (ld-nth (car ledL) 1) -1))
            (ledp (if (pair? ledL) (ld-nth (car ledL) 2) -1))
            (oba (ld-obs-after obsL)))
        (print "LD-MARU unsound=" unsound " lost=" (ld-len lost) " receipts=" nrcp
               " dup=" dup " ungrounded=" bad " missing=" missing "\n")
        (print "LD-MARU-FIELDS touched_recalc=" rtouched " ledger_touched=" ledt
               " preserved_recalc=" rpres " ledger_preserved=" ledp
               " obs_after_field=" oba " recomputed_after=" (if (= 1 unsound) 1 0) "\n")
        (print "LD-MARU-LEDGER ledger_receipts=" lr " recomputed=" nrcp
               " ledger_unsound=" lu " recomputed_unsound=" unsound "\n")
        (if (and (= unsound 0) (= dup 0) (= bad 0) (= missing 0) (= lr nrcp)
                 (= rtouched ledt) (= rpres ledp) (= lu unsound) (= oba unsound))
            (print "LD-PARITY-PASS\n")
            (print "LD-PARITY-FAIL\n")))
      0)))

(define-function ld-map-first (rs) (if (pair? rs) (cons (ld-nth (car rs) 1) (ld-map-first (cdr rs))) ()))
(define-function ld-count-missing (lost rcp n)
  (if (pair? lost)
      (ld-count-missing (cdr lost) rcp (if (= 1 (ld-member (car lost) (ld-map-first rcp))) n (+ n 1)))
    n))

(ld-main)