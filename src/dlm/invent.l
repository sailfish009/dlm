;;; invent.l — 후보 발명(0.0290): 관측만으로 어휘 감각과 규칙을 생성·선택.
;;;
;;; 주어진 것: 사실 7개, 관측 16개(문장 + 오라클 yes/no), 커널 술어 서명(pos_edge/neg_edge).
;;; 주어지지 않은 것: 어떤 단어가 어떤 술어인지, 어떤 규칙이 필요한지.
;;;
;;; 발명 공간(사전등록):
;;;   미지 동사 → {pos_edge, neg_edge} × 어휘 범주 V
;;;   미지 명사 → mg-sing 복수 가설 1개(단수 + 동치쌍)
;;;   규칙 → 관측 술어 위 chain-2 전체 격자 p(x,z) :- q(x,y), r(y,z)
;;; 선택: score = 100×관측오류 + 5×규칙수 (동점: 규칙·감각 편집이 적은 쪽)
;;;
;;; 선행 조건: logic, infer, proof, morph, nm, pname, langdata, bridge, morphgen(mg-sing).

(define *iv-preds* (list 'pos_edge 'neg_edge))
(define *iv-senses* ())
(define *iv-rules* ())
(define *iv-cost* 0)
(define *iv-facts* ())
(define *iv-obs* ())
(define *iv-shuf* ())
(define *iv-held* ())
(define *iv-neg* ())
(define *xr-obs* ())
(define *xr-held* ())
(define *xr-neg* ())
(define *iv-lexicon0* ())
(define *iv-lf0* ())
(define *iv-pn-verb0* ())
(define *iv-pn-pred0* ())
(define *iv-norm0* ())

;; ---------- 표 적용 ----------
(define-function iv-snap ()
  (list *lexicon* *lf-lex* *pn-verb* *pn-pred* *pn-norm* *pn-norm-on*))
(define-function iv-restore (s)
  (set *lexicon* (l-nth s 0)) (set *lf-lex* (l-nth s 1)) (set *pn-verb* (l-nth s 2))
  (set *pn-pred* (l-nth s 3)) (set *pn-norm* (l-nth s 4)) (set *pn-norm-on* (l-nth s 5)) 0)

(define-function iv-apply (rec)
  (set *lexicon* (cons (list (l-nth rec 0) (l-nth rec 1)) *lexicon*))
  (set *lf-lex* (cons (l-nth rec 2) *lf-lex*))
  (if (l-nth rec 3) (set *pn-verb* (cons (list (l-nth rec 0) (l-nth rec 3) "tr") *pn-verb*)))
  (if (pair? (l-nth rec 6))
    (begin (set *pn-norm* (cons (l-nth rec 6) *pn-norm*)) (set *pn-norm-on* 1)))
  0)

;; ---------- 관측 파싱/명명 ----------
(define-function iv-parse (toks)
  (sm-reset toks *lexicon*)
  (let ((ns (sm-cell "S" 0 (sm-len toks))))
    (if (pair? ns) (car ns) ())))
(define-function iv-name (tree)
  (let ((as (pn-atoms (sm-sem tree)))) (if (pair? as) (car as) ())))
(define-function iv-atom-of (toks)
  (let ((t (iv-parse toks))) (if (pair? t) (iv-name t) ())))
(define-function iv-ask (rules atom)
  (if (not (pair? atom)) "no"
    (if (l-lookup atom (l-nth (l-close *iv-facts* rules 8000) 1)) "yes" "no")))

;; ---------- 미지어 발견 ----------
(define-function iv-word-known? (w) (if (pair? (lf-entry w)) true false))
(define-function iv-scan-toks (toks i acc)
  (if (not (pair? toks)) acc
    (if (iv-word-known? (car toks)) (iv-scan-toks (cdr toks) (+ i 1) acc)
      (if (l-member? (car toks) acc) (iv-scan-toks (cdr toks) (+ i 1) acc)
        (iv-scan-toks (cdr toks) (+ i 1) (cons (car toks) acc))))))

(define-function iv-scan (obs acc)
  (if (not (pair? obs)) acc
    (iv-scan (cdr obs) (iv-scan-toks (car (cdr (car obs))) 0 acc))))
;; 동사 위치(토큰 1)에 나타나면 동사, 아니면 명사
(define-function iv-verb-pos? (w obs)
  (if (not (pair? obs)) false
    (let ((toks (car (cdr (car obs)))))
      (if (and (pair? (cdr toks)) (equal w (l-nth toks 1))) true (iv-verb-pos? w (cdr obs))))))

;; ---------- 가설 생성 ----------
(define-function iv-verb-hyps (w preds)
  (if (not (pair? preds)) ()
    (cons (list w (list "V") (list w "V" 3 0 -1 "tr") (car preds) () () ())
          (iv-verb-hyps w (cdr preds)))))
(define-function iv-noun-hyps (w)
  (let ((sg (mg-sing w)))
    (if (equal sg "") ()
      (list (list w (list "A" "N") (list w "N" -1 1 -1 "noun") () () () (list w sg))))))
(define-function iv-hyps-of (w obs)
  (if (iv-verb-pos? w obs) (iv-verb-hyps w *iv-preds*) (iv-noun-hyps w)))

;; 데카르트 곱(가설 조합): 단어별 선택지 목록 → 조합 목록
(define-function iv-cons-all (x xs acc)
  (if (not (pair? xs)) acc (iv-cons-all x (cdr xs) (cons (cons x (car xs)) acc))))
(define-function iv-flat (choices rest acc)
  (if (not (pair? choices)) acc
    (iv-flat (cdr choices) rest (l-append acc (iv-cons-all (car choices) rest ())))))
(define-function iv-combos (hyps)
  (if (not (pair? hyps)) (list ())
    (iv-flat (car hyps) (iv-combos (cdr hyps)) ())))

;; ---------- 규칙 격자 ----------
(define-function iv-rule-of (p q r)
  (l-rule (l-atom p (list (l-var 'x) (l-var 'z)))
          (list (l-atom q (list (l-var 'x) (l-var 'y)))
                (l-atom r (list (l-var 'y) (l-var 'z))))))
(define-function iv-space-r (p q rs acc)
  (if (not (pair? rs)) acc
    (iv-space-r p q (cdr rs) (cons (iv-rule-of p q (car rs)) acc))))
(define-function iv-space-q (p qs acc)
  (if (not (pair? qs)) acc
    (iv-space-q p (cdr qs) (iv-space-r p (car qs) *iv-preds* acc))))
(define-function iv-space (ps acc)
  (if (not (pair? ps)) acc
    (iv-space (cdr ps) (iv-space-q (car ps) *iv-preds* acc))))

;; ---------- 채점 ----------
;; labels: 관측별 정답 문자열 목록(obs 순서)
(define-function iv-errors (obs labels i rules acc)
  (if (not (pair? obs)) acc
    (let* ((o (car obs)) (a (iv-atom-of (car (cdr o))))
           (got (iv-ask rules a)) (exp (car labels)))
      (iv-errors (cdr obs) (cdr labels) (+ i 1) rules
        (+ acc (if (equal got exp) 0 1))))))

(define *iv-atoms* ())
(define-function iv-set-atoms (obs acc)
  (if (not (pair? obs)) acc
    (iv-set-atoms (cdr obs) (l-append acc (list (iv-atom-of (car (cdr (car obs)))))))))
(define-function iv-errors-t (table atoms labels acc)
  (if (not (pair? atoms)) acc
    (let* ((a (car atoms)) (exp (car labels))
           (got (if (and (pair? a) (l-lookup a table)) "yes" "no")))
      (iv-errors-t table (cdr atoms) (cdr labels)
        (+ acc (if (equal got exp) 0 1))))))
(define-function iv-errors-c (atoms labels rules acc)
  (iv-errors-t (l-nth (l-close *iv-facts* rules 8000) 1) atoms labels acc))

(define-function iv-has-rule? (r rs)
  (if (not (pair? rs)) false (if (equal r (car rs)) true (iv-has-rule? r (cdr rs)))))

;; 그리디: 오류를 줄이는 규칙만 추가(엄격 감소), 평가 횟수 기록
(define-function iv-greedy (labels rules)
  (let* ((base (iv-errors-c *iv-atoms* labels rules 0))
         (best base) (br ()) (found 0))
    (list-do cand (iv-space *iv-preds* ())
      (if (not (iv-has-rule? cand rules))
        (begin
          (set *iv-cost* (+ *iv-cost* 1))
          (let ((e (iv-errors-c *iv-atoms* labels (l-append rules (list cand)) 0)))
            (if (< e best) (begin (set best e) (set br cand) (set found 1)))))))
    (if (= found 0) (list rules base)
      (iv-greedy labels (l-append rules (list br))))))

;; ---------- 감각 조합 탐색 ----------
(define-function iv-eval-combo (combo labels)
  (let ((s (iv-snap)))
    (iv-restore (list *iv-lexicon0* *iv-lf0* *iv-pn-verb0* *iv-pn-pred0* *iv-norm0* 0))
    (list-do rec combo (iv-apply rec))
    (set *iv-atoms* (iv-set-atoms *iv-obs* ()))
    (let* ((g (iv-greedy labels ()))
           (rules (car g)) (errs (car (cdr g)))
           (score (+ (* 100 errs) (* 5 (l-len rules)))))
      (iv-restore s)
      (list score errs rules combo))))

(define-function iv-pick (combos labels best)
  (if (not (pair? combos)) best
    (let ((r (iv-eval-combo (car combos) labels)))
      (iv-pick (cdr combos) labels
        (if (or (not (pair? best)) (< (car r) (car best))) r best)))))

;; ---------- 최종 적용/평가 ----------
(define-function iv-apply-combo (combo rules)
  (iv-restore (list *iv-lexicon0* *iv-lf0* *iv-pn-verb0* *iv-pn-pred0* *iv-norm0* 0))
  (list-do rec combo (iv-apply rec))
  (set *iv-rules* rules)
  (set *iv-atoms* (iv-set-atoms *iv-obs* ())) 0)

;; ---------- cert ----------
(define *iv-subs* (list "pest" "weed" "flood" "crop"))
(define *iv-objs* (list "damage" "yield" "growth" "loss"))
(define *iv-v2* (list (list "causes" 'pos_edge) (list "decreases" 'neg_edge)))
(define-function iv-vsign (v) (let ((r (pn-assoc1 v *iv-v2*))) (if (pair? r) (car (cdr r)) 'pos_edge)))
(define-function iv-sem (s v o) (list 'clause (list 'np s) (list 'vp v (list 'np o))))
(define-function iv-exp (s v o) (l-atom (iv-vsign v) (list s o)))
(define-function iv-nm-ok (s v o)
  (let ((a (lg-name1 (iv-sem s v o))) (e (iv-exp s v o)))
    (if (and (pair? a) (lg-same? a e)) 1 0)))
(define-function iv-rt-ok (s v o)
  (let ((r (lg-roundtrip (iv-exp s v o) (fg-decl11)))) (if (l-nth r 4) 1 0)))
(define-function iv-nm-o-acc (s v os acc)
  (if (not (pair? os)) acc (iv-nm-o-acc s v (cdr os) (+ acc (iv-nm-ok s v (car os))))))
(define-function iv-nm-o (s v acc)
  (if (not (pair? *iv-objs*)) acc (iv-nm-o-acc s v *iv-objs* acc)))
(define-function iv-nm-v (s vs acc)
  (if (not (pair? vs)) acc (iv-nm-v s (cdr vs) (iv-nm-o s (car (car vs)) acc))))
(define-function iv-nm (ss vs acc)
  (if (not (pair? ss)) acc (iv-nm (cdr ss) vs (iv-nm-v (car ss) vs acc))))
(define-function iv-rt-o-acc (s v os acc)
  (if (not (pair? os)) acc (iv-rt-o-acc s v (cdr os) (+ acc (iv-rt-ok s v (car os))))))
(define-function iv-rt-o (s v acc)
  (if (not (pair? *iv-objs*)) acc (iv-rt-o-acc s v *iv-objs* acc)))
(define-function iv-rt-v (s vs acc)
  (if (not (pair? vs)) acc (iv-rt-v s (cdr vs) (iv-rt-o s (car (car vs)) acc))))
(define-function iv-rt-acc (ss vs acc)
  (if (not (pair? ss)) acc (iv-rt-acc (cdr ss) vs (iv-rt-v (car ss) vs acc))))

;; 논리 cert: 4증명
(define-function iv-lf-facts ()
  (list (l-fact "c1" (l-atom 'pos_edge (list "pest" "damage")))
        (l-fact "c2" (l-atom 'pos_edge (list "damage" "loss")))
        (l-fact "c3" (l-atom 'neg_edge (list "damage" "growth")))))
(define-function iv-lf-rules ()
  (list (iv-rule-of 'pos_edge 'pos_edge 'pos_edge)
        (iv-rule-of 'neg_edge 'pos_edge 'neg_edge)))
(define-function iv-proof-ok? (facts rules goal)
  (let* ((r (p-prove facts rules goal 4000)) (pr (l-nth r 2)))
    (and (equal (l-nth r 1) 'proof) (p-proof-check facts rules goal pr))))
(define-function iv-logic-cert ()
  (let* ((f (iv-lf-facts)) (r (iv-lf-rules))
         (g1 (l-atom 'pos_edge (list "pest" "loss")))
         (g2 (l-atom 'neg_edge (list "pest" "growth"))))
    (+ (if (iv-proof-ok? f r g1) 1 0)
       (if (iv-proof-ok? f r g2) 1 0)
       (if (iv-proof-ok? (list (l-fact "i1" (l-atom 'isa (list "cat" "mammal")))
                               (l-fact "i2" (l-atom 'isa (list "mammal" "animal"))))
                         (list (iv-rule-of 'isa 'isa 'isa))
                         (l-atom 'isa (list "cat" "animal"))) 1 0)
       (if (iv-proof-ok? f (list (l-nth r 1)) g1) 0 1))))

;; ---------- 실행 ----------
(define-function iv-reset ()
  (iv-restore (list *iv-lexicon0* *iv-lf0* *iv-pn-verb0* *iv-pn-pred0* *iv-norm0* 0)) 0)
(define-function iv-labels (obs acc)
  (if (not (pair? obs)) acc (iv-labels (cdr obs) (l-append acc (list (l-nth (car obs) 2))))))
(define-function iv-hyps-list (ws obs acc)
  (if (not (pair? ws)) acc (iv-hyps-list (cdr ws) obs (cons (iv-hyps-of (car ws) obs) acc))))
(define-function iv-held-ok (held n)
  (if (not (pair? held)) n
    (let* ((h (car held)) (a (iv-atom-of (l-nth h 1)))
           (ok (and (pair? a) (equal (iv-ask *iv-rules* a) (l-nth h 2)))))
      (iv-held-ok (cdr held) (+ n (if ok 1 0))))))
(define-function iv-neg-hold (negs n)
  (if (not (pair? negs)) n
    (let ((c (l-nth (l-close *iv-facts* *iv-rules* 8000) 1)))
      (iv-neg-hold (cdr negs) (+ n (if (l-lookup (car negs) c) 0 1))))))
(define-function iv-rule-text (rs)
  (if (not (pair? rs)) ""
    (concat-strings (symbol->string (l-pred (l-head (car rs))))
      (concat-strings "<-" (concat-strings (symbol->string (l-pred (l-nth (l-body (car rs)) 0)))
        (concat-strings "," (concat-strings (symbol->string (l-pred (l-nth (l-body (car rs)) 1)))
          (if (pair? (cdr rs)) (concat-strings " " (iv-rule-text (cdr rs))) ""))))))))

(define-function iv-iv-text (combo)
  (if (not (pair? combo)) ""
    (concat-strings (l-nth (car combo) 0) "->"
      (concat-strings (if (l-nth (car combo) 3) (symbol->string (l-nth (car combo) 3)) "plural")
        (if (pair? (cdr combo)) (concat-strings " " (iv-iv-text (cdr combo))) "")))))

(define *iv-labels* ())
(define *iv-ws* ())
(define *iv-combos* ())
(define *iv-best* ())

(define-function iv-main ()
  (set *iv-obs* *xr-obs*) (set *iv-held* *xr-held*) (set *iv-neg* *xr-neg*)
  (set *iv-labels* (iv-labels *iv-obs* ()))
  (set *iv-ws* (iv-scan *iv-obs* ()))
  (set *iv-combos* (iv-combos (iv-hyps-list *iv-ws* *iv-obs* ())))
  (print "UNKNOWN n=" (l-len *iv-ws*) " " *iv-ws* "\n")
  (print "SPACE senses=" (l-len *iv-combos*) " verbs=" (l-len *iv-preds*)
         " rules=" (l-len (iv-space *iv-preds* ())) "\n")
  (set *iv-cost* 0)
  (set *iv-best* (iv-pick *iv-combos* *iv-labels* ()))
  (set *iv-rules* (car (cdr (cdr *iv-best*))))
  (iv-apply-combo (car (cdr (cdr (cdr *iv-best*)))) *iv-rules*)
  (print "SEARCH cost=" *iv-cost* " errors=" (car (cdr *iv-best*)) " rules=" (l-len *iv-rules*)
         " senses=" (l-len (car (cdr (cdr (cdr *iv-best*))))) "\n")
  (print "RULES n=" (l-len *iv-rules*) " " (iv-rule-text *iv-rules*) "\n")
  (print "SENSES " (iv-iv-text (car (cdr (cdr (cdr *iv-best*))))) "\n")
  (print "OBS errors=" (iv-errors *iv-obs* *iv-labels* 0 *iv-rules* 0) "\n")
  (print "HELD " (iv-held-ok *iv-held* 0) "/" (l-len *iv-held*) "\n")
  (print "NEG " (iv-neg-hold *iv-neg* 0) "/" (l-len *iv-neg*) "\n")
  (print "CERT " (iv-nm *iv-subs* *iv-v2* 0) "/32 " (iv-rt-acc *iv-subs* *iv-v2* 0) "/32 "
         (iv-logic-cert) "/4\n")
  (set *iv-cost* 0)
  (set *iv-best* (iv-pick *iv-combos* *iv-shuf* ()))
  (print "SHUF errors=" (car (cdr *iv-best*)) " rules=" (l-len (car (cdr (cdr *iv-best*))))
         " perfect=" (if (= (car (cdr *iv-best*)) 0) 1 0) "\n")
  (print "END\n"))
