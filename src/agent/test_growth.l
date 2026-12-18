;;; 0517: 학습이 공리 세포를 낳는다 (반증 가능판).
;;; - 진리 = 데이터(홀드아웃 양성/음성 관측). 정답 규칙의 폐포가 아님.
;;; - 후보: 목표 머리 + 몸체 모양 7종 x (P1,P2) 혼합 술어(관측 술어에서).
;;; - 채택: 관측 음성을 금지로 둔 admit-rule. 선택: 홀드아웃 양/음 점수 최대.
;;; - 단계 1(gg)은 단계 0에서 배운 grandparent 를 몸체로 써야만 홀드아웃을 덮는다.

(define FACTS (list (list "a" "b") (list "b" "c") (list "c" "d") (list "d" "e") (list "e" "f")))
(define-function kreset ()
  (set pv-pairs FACTS) (set pv-prohibited ()) (set pv-sfacts ()) (set pv-srules ())
  (set pv-rules ()) (set pv-warrant ()) (set pv-withdrawn ()) (set pv-sguards ()) (rebuild))

(define-function ax2-body (sh b1 b2 x y z)
  (cond
    ((= sh 0) (list (l-atom b1 (list x y)) (l-atom b2 (list y z))))
    ((= sh 1) (list (l-atom b1 (list x y)) (l-atom b2 (list x z))))
    ((= sh 2) (list (l-atom b1 (list x y)) (l-atom b2 (list z y))))
    ((= sh 3) (list (l-atom b1 (list x z))))
    ((= sh 4) (list (l-atom b1 (list z x))))
    ((= sh 5) (list (l-atom b1 (list x z)) (l-atom b2 (list z x))))
    (true (list (l-atom b1 (list y x)) (l-atom b2 (list y z))))))
(define-function ax2-cand (head b1 b2 sh cid)
  (let* ((x (list 'var (string->symbol (concat-strings "x" (number->string cid)))))
         (y (list 'var (string->symbol (concat-strings "y" (number->string cid)))))
         (z (list 'var (string->symbol (concat-strings "z" (number->string cid))))))
    (l-rule (l-atom head (list x z)) (ax2-body sh b1 b2 x y z))))

(define ac-id 0)
(define-function ax2-cands (head preds)
  (set ac-id 0)
  (let ((out ()))
    (list-do b1 preds
      (list-do b2 preds
        (list-do sh (list 0 1 2 3 4 5 6)
          (set ac-id (+ ac-id 1))
          (set out (l-append out (list (ax2-cand head b1 b2 sh ac-id)))))))
    out))

(define-function covers (atoms cl)
  (let ((n 0)) (list-do a atoms (if (l-member? a cl) (set n (+ n 1)))) n))
(define-function holds (as cl)
  (l-map (lambda (p) (l-member? (l-atom 'gp2 (list "x")) cl)) as))

;;; 후보 시험: admit-rule 통과하면 홀드아웃 점수(양성 도출 + 음성 미도출), 아니면 -1
(define-function try-cand (cand head obsneg heldpos heldneg)
  (let ((saved pv-rules) (savedw pv-warrant) (saveda pv-admitted))
    (let ((r (admit-rule cand)))
      (let ((sc (if (equal (car r) 'accept)
                    (let ((cl (pv-closed)))
                      (+ (covers heldpos cl) (- (l-len heldneg) (covers heldneg cl))))
                    -1)))
        (set pv-rules saved) (set pv-warrant savedw) (set pv-admitted saveda)
        sc))))

(define-function learn-stage (head preds obsneg heldpos heldneg)
  (set pv-prohibited (l-map (lambda (p) (l-atom head p)) obsneg))
  (let ((best ()) (bs -1) (acc 0) (tot 0) (scs ()))
    (list-do c (ax2-cands head preds)
      (set tot (+ tot 1))
      (let ((sc (try-cand c head obsneg heldpos heldneg)))
        (if (>= sc 0) (set acc (+ acc 1)))
        (set scs (l-append scs (list sc)))
        (if (> sc bs) (begin (set bs sc) (set best c)))))
    (emit "STAGE" (list head acc tot bs))
    (emit "TIES" (list head (l-len (l-filter (lambda (x) (equal x bs)) scs))))
    (if (pair? best) (begin (let ((r (admit-rule best))) (emit "ADOPT" (list head (car r) best)))))
    (l-len pv-rules)))

;;; ---------- 단계 0: grandparent from parent ----------
(kreset)
(define P0 (list 'parent))
(emit "S0-OBS" (learn-stage 'grandparent P0
                (list '("a" "b") '("a" "d") '("a" "a") '("b" "a"))
                (list (l-atom 'grandparent (list "c" "e")) (l-atom 'grandparent (list "d" "f")))
                (list (l-atom 'grandparent (list "b" "c")) (l-atom 'grandparent (list "c" "a")))))
(emit "S0-CLOS" (l-len (pv-closed)))

;;; ---------- 단계 1: gg from {parent, grandparent} ----------
;;; gg = 3-step. parent 만 쓰는 후보(2-step)는 홀드아웃 양성 (a,d) 등을 덮지 못한다.
(define P1 (list 'parent 'grandparent))
(emit "S1-OBS" (learn-stage 'gg P1
                (list (list "a" "b") (list "a" "c") (list "a" "a") (list "b" "a"))
                (list (l-atom 'gg (list "c" "f")))
                (list (l-atom 'gg (list "c" "a")) (l-atom 'gg (list "d" "a")))))
(emit "S1-CLOS" (l-len (pv-closed)))
(emit "S1-BODY" (l-map (lambda (b) (l-pred b)) (l-body (l-nth pv-rules (- (l-len pv-rules) 1)))))
(emit "S1-PREDS" (let ((out ()))
  (list-do a (pv-closed) (if (l-member? (l-pred a) out) () (set out (l-append out (list (l-pred a))))))
  out))
