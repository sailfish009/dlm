;;; xrev.l — 경계 횡단 개정기 (0.0288).
;;;
;;; 계약:
;;;   관측(문장, 오라클 정답) → 실패 위치 진단
;;;     파싱/명명 실패        → 언어층(lang) 1-편집 (어휘 범주 + 6-튜플 + 명명 표 + 동치)
;;;     파싱 성공·커널 정답 불일치 → 도메인(basis) 1-편집 (후보 규칙 1개)
;;;   안전: 편집 전후 언어 cert(32 명명/왕복)와 논리 cert(4 증명) 회귀 0,
;;;         음성 원자(*xr-neg*)는 계속 미도출.
;;;   기권: 후보가 없거나 cert 를 깨면 편집하지 않는다(추측 금지).
;;;
;;; 정의 순서 원칙: 유틸 → 진단 → 편집 → cert → 선택 → 루프.

;; ---------- 상태(픽스처가 set) ----------
(define *xr-facts* ())
(define *xr-rules* ())
(define *xr-cand-rules* ())
(define *xr-obs* ())
(define *xr-held* ())
(define *xr-neg* ())
(define *xr-word-cands* ())
(define *xr-perms* ())
(define *xr-lexicon0* ())
(define *xr-lf0* ())
(define *xr-lf0* ())
(define *D* (fg-decl11))


(define *xr-pn-verb0* ())
(define *xr-pn-pred0* ())
(define *xr-norm0* ())
(define *xr-bn* 32)
(define *xr-br* 32)
(define *xr-lc* 4)
(define *xr-lang-edits* 0)
(define *xr-dom-edits* 0)
(define *xr-abstain* 0)
(define *xr-log* ())

;; 초기 표 스냅샷(로드 시점 = 모든 개정 이전). arm 은 여기로 되돌린다.
(set *xr-lexicon0* *lexicon*)
(set *xr-lf0* *lf-lex*)
(set *xr-pn-verb0* *pn-verb*)
(set *xr-pn-pred0* *pn-pred*)
(set *xr-norm0* *pn-norm*)

;; ---------- 진단 ----------
(define-function xr-parse (toks)
  (sm-reset toks *lexicon*)
  (let ((ns (sm-cell "S" 0 (sm-len toks))))
    (if (pair? ns) (car ns) ())))

(define-function xr-name (tree)
  (let ((as (pn-atoms (sm-sem tree)))) (if (pair? as) (car as) ())))

(define-function xr-ask (facts rules atom)
  (let ((c (l-close facts rules 4000)))
    (if (l-lookup atom (l-nth c 1)) "yes" "no")))

(define-function xr-known? (w) (if (pair? (lf-entry w)) true false))
(define-function xr-unknown (toks)
  (if (not (pair? toks)) ()
    (if (xr-known? (car toks)) (xr-unknown (cdr toks)) (car toks))))

;; 반환: (tag detail answer)
;;   tag = "lang" | "domain" | "ok"
;;   lang 세부: 미지어 문자열 또는 'surface
(define-function xr-locate (toks answer)
  (let ((tree (xr-parse toks)))
    (if (not tree)
      (list "lang" (xr-unknown toks) "-")
      (let ((atom (xr-name tree)))
        (if (not (pair? atom))
          (list "lang" (xr-unknown toks) "-")
          (let ((got (xr-ask *xr-facts* *xr-rules* atom)))
            (if (not (equal got answer))
              (list "domain" atom got)
              (let ((rt (lg-roundtrip atom *D*)))
                (if (l-nth rt 4) (list "ok" atom got) (list "lang" 'surface atom))))))))))

;; ---------- 언어 편집 ----------
(define-function xr-snap ()
  (list *lexicon* *lf-lex* *pn-verb* *pn-pred* *pn-norm* *pn-norm-on*))
(define-function xr-restore (s)
  (set *lexicon* (l-nth s 0)) (set *lf-lex* (l-nth s 1)) (set *pn-verb* (l-nth s 2))
  (set *pn-pred* (l-nth s 3)) (set *pn-norm* (l-nth s 4)) (set *pn-norm-on* (l-nth s 5)) 0)

;; record: (word cats lf pred p3 bare normpair) — 8 필드
(define-function xr-apply-word (r)
  (set *lexicon* (cons (list (l-nth r 0) (l-nth r 1)) *lexicon*))
  (set *lf-lex* (cons (l-nth r 2) *lf-lex*))
  (if (l-nth r 3)
    (set *pn-verb* (cons (list (l-nth r 0) (l-nth r 3) "tr") *pn-verb*)))
  (if (pair? (l-nth r 6))
    (begin (set *pn-norm* (cons (l-nth r 6) *pn-norm*)) (set *pn-norm-on* 1)))
  (set *xr-lang-edits* (+ *xr-lang-edits* 1))
  (set *xr-log* (l-append *xr-log* (list (list "lang" (l-nth r 0))))) 0)

(define-function xr-cands-of (w)
  (let ((r (pn-assoc1 w *xr-word-cands*))) (if (pair? r) (car (cdr r)) ())))

;; ---------- 언어/논리 cert ----------
;; 32 인과 문장: 명명 일치 수, 왕복 일치 수
(define *xr-subs* (list "pest" "weed" "flood" "crop"))
(define *xr-objs* (list "damage" "yield" "growth" "loss"))
(define *xr-v2* (list (list "causes" 'pos_edge) (list "decreases" 'neg_edge)))

(define-function xr-vsign (v) (let ((r (pn-assoc1 v *xr-v2*))) (if (pair? r) (car (cdr r)) 'pos_edge)))
(define-function xr-sem (s v o) (list 'clause (list 'np s) (list 'vp v (list 'np o))))
(define-function xr-exp (s v o) (l-atom (xr-vsign v) (list s o)))

(define-function xr-one-nm (s v o)
  (let ((a (lg-name1 (xr-sem s v o))) (e (xr-exp s v o)))
    (if (and (pair? a) (lg-same? a e)) 1 0)))
(define-function xr-one-rt (s v o)
  (let ((r (lg-roundtrip (xr-exp s v o) *D*))) (if (l-nth r 4) 1 0)))

(define-function xr-nm-objs (s v os acc)
  (if (not (pair? os)) acc (xr-nm-objs s v (cdr os) (+ acc (xr-one-nm s v (car os))))))
(define-function xr-rt-objs (s v os acc)
  (if (not (pair? os)) acc (xr-rt-objs s v (cdr os) (+ acc (xr-one-rt s v (car os))))))
(define-function xr-nm-vs (s vs acc)
  (if (not (pair? vs)) acc (xr-nm-vs s (cdr vs) (xr-nm-objs s (car (car vs)) *xr-objs* acc))))
(define-function xr-rt-vs (s vs acc)
  (if (not (pair? vs)) acc (xr-rt-vs s (cdr vs) (xr-rt-objs s (car (car vs)) *xr-objs* acc))))
(define-function xr-nm-count (ss acc)
  (if (not (pair? ss)) acc (xr-nm-count (cdr ss) (xr-nm-vs (car ss) *xr-v2* acc))))
(define-function xr-rt-count (ss acc)
  (if (not (pair? ss)) acc (xr-rt-count (cdr ss) (xr-rt-vs (car ss) *xr-v2* acc))))

;; 논리 cert: 0287 커널 픽스처 4증명 (이행/부호합성/isa/반사실)
(define-function xr-lf-facts ()
  (list (l-fact "c1" (l-atom 'pos_edge (list "pest" "damage")))
        (l-fact "c2" (l-atom 'pos_edge (list "damage" "loss")))
        (l-fact "c3" (l-atom 'neg_edge (list "damage" "growth")))))
(define-function xr-lf-rules ()
  (list (l-rule (l-atom 'pos_edge (list (l-var 'x) (l-var 'z)))
                (list (l-atom 'pos_edge (list (l-var 'x) (l-var 'y)))
                      (l-atom 'pos_edge (list (l-var 'y) (l-var 'z)))))
        (l-rule (l-atom 'neg_edge (list (l-var 'x) (l-var 'z)))
                (list (l-atom 'pos_edge (list (l-var 'x) (l-var 'y)))
                      (l-atom 'neg_edge (list (l-var 'y) (l-var 'z)))))))
(define-function xr-proof-ok? (facts rules goal)
  (let* ((r (p-prove facts rules goal 4000)) (pr (l-nth r 2)))
    (and (equal (l-nth r 1) 'proof) (p-proof-check facts rules goal pr))))
(define-function xr-logic-cert ()
  (let* ((f (xr-lf-facts)) (r (xr-lf-rules))
         (g1 (l-atom 'pos_edge (list "pest" "loss")))
         (g2 (l-atom 'neg_edge (list "pest" "growth"))))
    (+ (if (xr-proof-ok? f r g1) 1 0)
       (if (xr-proof-ok? f r g2) 1 0)
       (if (xr-proof-ok? (list (l-fact "i1" (l-atom 'isa (list "cat" "mammal")))
                               (l-fact "i2" (l-atom 'isa (list "mammal" "animal"))))
                         (list (l-rule (l-atom 'isa (list (l-var 'x) (l-var 'z)))
                                       (list (l-atom 'isa (list (l-var 'x) (l-var 'y)))
                                             (l-atom 'isa (list (l-var 'y) (l-var 'z))))))
                         (l-atom 'isa (list "cat" "animal"))) 1 0)
       (if (xr-proof-ok? f (list (l-nth r 1)) g1) 0 1))))

;; ---------- 후보 선택 ----------
;; 언어 후보: 적용 → 그 문장이 더 이상 lang 실패가 아니고, 32 명명/왕복과 논리 cert 가 불변
(define-function xr-try-word (rec toks answer bn br lc)
  (let* ((snap (xr-snap)))
    (xr-apply-word rec)
    (let* ((tag (car (xr-locate toks answer)))
           (ok (and (not (equal tag "lang"))
                    (= (xr-nm-count *xr-subs* 0) bn)
                    (= (xr-rt-count *xr-subs* 0) br)
                    (= (xr-logic-cert) lc))))
      (xr-restore snap)
      (set *xr-lang-edits* (- *xr-lang-edits* 1))
      (set *xr-log* (l-filter (lambda (x) (not (equal x (list "lang" (l-nth rec 0))))) *xr-log*))
      ok)))
(define-function xr-pick-word (w toks answer bn br lc)
  (let ((out ()))
    (list-do rec (xr-cands-of w)
      (if (and (not out) (xr-try-word rec toks answer bn br lc)) (set out rec)))
    out))

;; 도메인 후보: 목표 도출 + 음성 원자 미도출
(define-function xr-neg-ok1? (negs rules)
  (if (not (pair? negs)) true
    (if (equal (xr-ask *xr-facts* rules (car negs)) "yes") false
      (xr-neg-ok1? (cdr negs) rules))))
(define-function xr-neg-ok? (rules) (xr-neg-ok1? *xr-neg* rules))
(define-function xr-pick-rule (atom)
  (let ((out ()))
    (list-do r *xr-cand-rules*
      (if (and (not out)
               (equal (xr-ask *xr-facts* (l-append *xr-rules* (list r)) atom) "yes")
               (xr-neg-ok? (l-append *xr-rules* (list r))))
        (set out r)))
    out))
(define-function xr-apply-rule (r)
  (set *xr-rules* (l-append *xr-rules* (list r)))
  (set *xr-dom-edits* (+ *xr-dom-edits* 1))
  (set *xr-log* (l-append *xr-log* (list (list "domain" "rule")))) 0)

;; ---------- 한 관측 개정 루프 ----------
(define-function xr-fix (toks answer bn br lc depth)
  (if (>= depth 3) (begin (set *xr-abstain* (+ *xr-abstain* 1)) (list "abstain" depth 0))
    (let* ((loc (xr-locate toks answer)) (tag (car loc)) (det (car (cdr loc))))
      (if (equal tag "ok") (list "ok" depth 1)
        (if (equal tag "lang")
          (if (not (string? det))
            (begin (set *xr-abstain* (+ *xr-abstain* 1)) (list "abstain" depth 0))
            (let ((rec (xr-pick-word det toks answer bn br lc)))
              (if (not (pair? rec))
                (begin (set *xr-abstain* (+ *xr-abstain* 1)) (list "abstain" depth 0))
                (begin (xr-apply-word rec)
                       (xr-fix toks answer bn br lc (+ depth 1))))))
          (let ((r (xr-pick-rule det)))
            (if (not (pair? r))
              (begin (set *xr-abstain* (+ *xr-abstain* 1)) (list "abstain" depth 0))
              (begin (xr-apply-rule r)
                     (xr-fix toks answer bn br lc (+ depth 1))))))))))

;; ---------- 전체 실행 ----------
(define-function xr-run-obs (obs bn br lc out)
  (if (not (pair? obs)) out
    (let* ((o (car obs)) (id (l-nth o 0)) (toks (l-nth o 1)) (ans (l-nth o 2))
           (first (car (xr-locate toks ans)))
           (res (xr-fix toks ans bn br lc 0)))
      (print "LOC " id " first=" first " out=" (car res) " depth=" (car (cdr res)) "\n")
      (xr-run-obs (cdr obs) bn br lc (cons (list id (car res)) out)))))

(define-function xr-obs-ok? (obs)
  (if (not (pair? obs)) true
    (let* ((o (car obs)) (loc (xr-locate (l-nth o 1) (l-nth o 2))))
      (if (equal (car loc) "ok") (xr-obs-ok? (cdr obs)) false))))

(define-function xr-held-ok (held n)
  (if (not (pair? held)) n
    (let* ((h (car held)) (loc (xr-locate (l-nth h 1) (l-nth h 2))))
      (xr-held-ok (cdr held) (+ n (if (equal (car loc) "ok") 1 0))))))

(define-function xr-neg-hold (negs n)
  (if (not (pair? negs)) n
    (xr-neg-hold (cdr negs)
      (+ n (if (equal (xr-ask *xr-facts* *xr-rules* (car negs)) "no") 1 0)))))

;; ---------- 기권 없는 실행(게이트 본체) ----------
(define-function xr-main ()
  (set *xr-lang-edits* 0) (set *xr-dom-edits* 0) (set *xr-abstain* 0) (set *xr-log* ())
  (let ((bn (xr-nm-count *xr-subs* 0)) (br (xr-rt-count *xr-subs* 0)) (lc (xr-logic-cert)))
    (print "CERT before lang=" bn "/32 rt=" br "/32 logic=" lc "/4\n")
    (xr-run-obs *xr-obs* bn br lc ())
    (print "EDITS lang=" *xr-lang-edits* " domain=" *xr-dom-edits*
           " abstain=" *xr-abstain* " log=" *xr-log* "\n")
    (print "AFTER cert lang=" (xr-nm-count *xr-subs* 0) "/32 rt=" (xr-rt-count *xr-subs* 0)
           "/32 logic=" (xr-logic-cert) "/4\n"))
  (print "RESOLVE " (if (xr-obs-ok? *xr-obs*) 1 0) "\n")
  (print "HELD " (xr-held-ok *xr-held* 0) "/" (l-len *xr-held*) "\n")
  (print "NEGHOLD " (xr-neg-hold *xr-neg* 0) "/" (l-len *xr-neg*) "\n")
  (print "TABLES lex=" (l-len *lexicon*) " lf=" (l-len *lf-lex*) " rules=" (l-len *xr-rules*)
         " norm=" *pn-norm-on* "\n")
  (print "END\n"))
;; ---------- 능동 vs 무작위 질의 (G2) ----------
;; 관측 1건 = 오라클 질의 1회. 일관성 = held-out 10문장 전부 일치(파싱+커널 정답).
;; 능동: 현재 상태에서 실패 중인 관측을 먼저(언어 실패 > 도메인 실패), 동점은 id 순.
(define-function xr-pick-flat (rem)
  (let ((i 0) (n (l-len rem)) (bi 0) (bs -1))
    (while (< i n)
      (let* ((o (l-nth *xr-obs* (l-nth rem i)))
             (loc (xr-locate (l-nth o 1) (l-nth o 2)))
             (s (if (equal (car loc) "lang") 3 (if (equal (car loc) "domain") 2 0))))
        (if (> s bs) (begin (set bs s) (set bi i))))
      (set i (+ i 1)))
    (l-nth rem bi)))

(define-function xr-consistent? () (= (xr-held-ok *xr-held* 0) (l-len *xr-held*)))

(define-function xr-obs-by-id (id obs)
  (if (not (pair? obs)) ()
    (if (= id (l-nth (car obs) 0)) (car obs) (xr-obs-by-id id (cdr obs)))))

(define-function xr-remove-id (id xs)
  (if (not (pair? xs)) () (if (= id (car xs)) (cdr xs) (cons (car xs) (xr-remove-id id (cdr xs))))))

(define-function xr-reset ()
  (set *lexicon* *xr-lexicon0*) (set *lf-lex* *xr-lf0*)
  (set *pn-verb* *xr-pn-verb0*) (set *pn-pred* *xr-pn-pred0*)
  (set *pn-norm* *xr-norm0*) (set *pn-norm-on* 0)
  (set *xr-rules* ()) (set *xr-lang-edits* 0) (set *xr-dom-edits* 0)
  (set *xr-abstain* 0) (set *xr-log* ()) 0)

;; 질의 루프. mode = "active" | "random"
;; 주의: while 본문 안에서는 파서 호출 사슬을 1단(직접 xr-locate)으로 유지한다.
;;       (Maru 런타임이 루프+중첩 래퍼 호출에서 segfault 하는 사례를 0.0288 에서 관측)
(define-function xr-arm (rem mode)
  (if (xr-consistent?) 0
    (if (not (pair? rem)) 99
      (let* ((id (if (equal mode "active") (xr-pick-flat rem) (car rem)))
             (o (xr-obs-by-id id *xr-obs*)))
        (xr-fix (l-nth o 1) (l-nth o 2) *xr-bn* *xr-br* *xr-lc* 0)
        (+ 1 (xr-arm (xr-remove-id id rem) mode))))))

(define-function xr-ids (obs acc)
  (if (not (pair? obs)) acc (xr-ids (cdr obs) (cons (l-nth (car obs) 0) acc))))
(define-function xr-active-arm ()
  (xr-reset)
  (xr-arm (xr-ids *xr-obs* ()) "active"))

(define-function xr-random-arms (perms acc)
  (if (not (pair? perms)) acc
    (begin
      (xr-reset)
      (xr-random-arms (cdr perms) (cons (xr-arm (car perms) "random") acc)))))

;; 중앙값(정렬 후 가운데)
(define-function xr-ins (x xs)
  (if (not (pair? xs)) (list x)
    (if (<= x (car xs)) (cons x xs) (cons (car xs) (xr-ins x (cdr xs))))))
(define-function xr-sort (xs)
  (if (not (pair? xs)) () (xr-ins (car xs) (xr-sort (cdr xs)))))
(define-function xr-med (xs)
  (let ((s (xr-sort xs)) (n (l-len xs))) (l-nth s (/ n 2))))

(define-function xr-arm-main ()
  (set *xr-bn* (xr-nm-count *xr-subs* 0))
  (set *xr-br* (xr-rt-count *xr-subs* 0))
  (set *xr-lc* (xr-logic-cert))
  (let ((a (xr-active-arm)) (rs (xr-random-arms *xr-perms* ())))
    (print "ACTIVE q=" a "\n")
    (print "RANDOM q=" rs " median=" (xr-med rs) " min=" (l-nth (xr-sort rs) 0)
           " max=" (l-nth (xr-sort rs) (- (l-len rs) 1)) "\n"))
  0)

;; ---------- 대조군: 틀린 후보는 기각되는가 ----------
(define-function xr-rule-idx (r rules i)
  (if (not (pair? rules)) -1 (if (equal r (car rules)) i (xr-rule-idx r (cdr rules) (+ i 1)))))

(define-function xr-control-words (ws acc)
  (if (not (pair? ws)) acc
    (let* ((w (car ws))
           (cs (xr-cands-of w))
           (wrong (if (pair? (cdr cs)) (car (cdr cs)) ()))
           (snap (xr-snap))
           (ok (if (pair? wrong)
                 (begin (xr-apply-word wrong)
                        (let* ((toks (if (equal w "harms") (list "flood" "harms" "yield")
                                         (list "pest" "boosts" "damage")))
                               (t (car (xr-locate toks "yes"))))
                          (set *xr-lang-edits* (- *xr-lang-edits* 1))
                          (set *xr-log* (cdr *xr-log*))
                          (xr-restore snap)
                          (not (equal t "ok"))))
                 false)))
      (print "CONTROL word=" w " rejected=" (if ok 1 0) "\n")
      (xr-control-words (cdr ws) (+ acc (if ok 1 0))))))

(define-function xr-control-main ()
  (xr-reset)
  (print "CONTROL-WORDS " (xr-control-words (list "harms" "boosts") 0) "/2\n")
  (xr-reset)
  (define g1 (l-atom 'pos_edge (list "pest" "loss")))
  (define g2 (l-atom 'neg_edge (list "pest" "yield")))
  (let ((r1 (xr-pick-rule g1)) (r2 (xr-pick-rule g2)))
    (print "CONTROL-RULES i1=" (xr-rule-idx r1 *xr-cand-rules* 0)
           " i2=" (xr-rule-idx r2 *xr-cand-rules* 0) "\n"))
  0)
