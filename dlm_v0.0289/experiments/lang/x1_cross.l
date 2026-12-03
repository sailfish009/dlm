;;; x1_cross.l — dlm 0.0287 교차 경계 게이트 (언어층 → 커널 → 증명 → 표면).
;;;
;;; 사전등록(이 파일을 쓰기 전에 docs/release-0287.md 에 기록):
;;;   G-CROSS-a 명명: 인과 문장 32개의 원자가 기대 원자와 일치 (>= 32/32)
;;;   G-CROSS-b 왕복: 실현 토큰이 두 판정기(fg/lf)를 통과하고 역파싱이 같은 원자 (>= 32/32)
;;;   G-CROSS-c 셔플: 술어 부호 반전 팔의 일치는 0/32 (사용되는 사상의 증거)
;;;   G-CROSS-d 커널: l-close 가 목표 2개를 도출하고 새 사실 수가 2
;;;   G-CROSS-e 증명: p-prove + p-proof-check 통과, 규칙 사용 1개 이상, 반사실(규칙 제거) 실패
;;;   G-CROSS-f 증명→표면: 증명된 결론의 실현·역파싱이 같은 원자
;;;   G-CROSS-g isa 사슬: 이행 규칙 도출 + 증명 + 실현 왕복 (언어층이 인과에 과적합되지 않음)

(define *D* (fg-decl11))

;; ---------- 인과 픽스처 (32문장) ----------
(define *x1-subs* (list "pest" "weed" "flood" "crop"))
(define *x1-objs* (list "damage" "yield" "growth" "loss"))
(define *x1-verbs* (list (list "causes" 'pos_edge) (list "decreases" 'neg_edge)))

(define-function x1-sign (v)
  (let ((r (pn-assoc1 v *x1-verbs*))) (if (pair? r) (car (cdr r)) 'pos_edge)))

(define-function x1-expected (s v o)
  (l-atom (x1-sign v) (list s o)))

(define-function x1-name-ok (s v o)
  (let ((a (lg-name1 (lg-sem-tr s v o))) (e (x1-expected s v o)))
    (if (and (pair? a) (lg-same? a e)) 1 0)))

(define-function x1-shuf-ok (s v o)
  (let* ((a (lg-name1 (lg-sem-tr s v o))) (e (x1-expected s v o))
         (sp (if (pair? a) (l-atom (lg-shuf-of (l-pred a)) (l-args a)) ())))
    (if (lg-same? sp e) 1 0)))

(define-function x1-rt-ok (s v o)
  (let* ((e (x1-expected s v o)) (r (lg-roundtrip e *D*)))
    (if (car (cdr (cdr (cdr (cdr r))))) 1 0)))

(define-function x1-one (s v o acc)
  (let ((a (l-nth acc 0)) (b (l-nth acc 1)) (c (l-nth acc 2)))
    (list (+ a (x1-name-ok s v o)) (+ b (x1-rt-ok s v o)) (+ c (x1-shuf-ok s v o)))))

(define-function x1-objs (s v os acc)
  (if (not (pair? os)) acc (x1-objs s v (cdr os) (x1-one s v (car os) acc))))
(define-function x1-verbs (s vs acc)
  (if (not (pair? vs)) acc (x1-verbs s (cdr vs) (x1-objs s (car (car vs)) *x1-objs* acc))))
(define-function x1-subs (ss acc)
  (if (not (pair? ss)) acc (x1-subs (cdr ss) (x1-verbs (car ss) *x1-verbs* acc))))

;; ---------- 커널 픽스처 ----------
(define-function x1-facts ()
  (list (lg-fact "f1" (l-atom 'pos_edge (list "pest" "damage")))
        (lg-fact "f2" (l-atom 'pos_edge (list "damage" "loss")))
        (lg-fact "f3" (lg-atom 'neg_edge (list "damage" "growth")))))

(define-function x1-rules ()
  (list
    (lg-rule (l-atom 'pos_edge (list (l-var (quote x)) (l-var (quote z))))
             (list (l-atom 'pos_edge (list (l-var (quote x)) (l-var (quote y))))
                   (l-atom 'pos_edge (list (l-var (quote y)) (l-var (quote z))))))
    (lg-rule (l-atom 'neg_edge (list (l-var (quote x)) (l-var (quote z))))
             (list (l-atom 'pos_edge (list (l-var (quote x)) (l-var (quote y))))
                   (lg-atom 'neg_edge (list (l-var (quote y)) (l-var (quote z))))))))

(define *x1-g1* (l-atom 'pos_edge (list "pest" "loss")))
(define *x1-g2* (l-atom 'neg_edge (list "pest" "growth")))

;; ---------- isa 사슬 ----------
(define-function x1-isa-facts ()
  (list (lg-fact "i1" (l-atom 'isa (list "cat" "mammal")))
        (lg-fact "i2" (l-atom 'isa (list "mammal" "animal")))))
(define-function x1-isa-rules ()
  (list (lg-rule (l-atom 'isa (list (l-var (quote x)) (l-var (quote z))))
                 (list (l-atom 'isa (list (l-var (quote x)) (l-var (quote y))))
                       (l-atom 'isa (list (l-var (quote y)) (l-var (quote z))))))))
(define *x1-g3* (l-atom 'isa (list "cat" "animal")))

;; ---------- 실행 ----------
(define *x1* (x1-subs *x1-subs* (list 0 0 0)))
(print "LANG n=" (* 4 2 4) " naming=" (l-nth *x1* 0) " rt=" (l-nth *x1* 1)
       " shuf=" (l-nth *x1* 2) "\n")

(define *x1-f* (x1-facts))
(define *x1-r* (x1-rules))
(define *x1-c* (lg-close *x1-f* *x1-r* 4000))
(define *x1-new* (lg-new-count *x1-f* *x1-c*))
(print "CLOSE status=" (l-nth *x1-c* 0) " new=" *x1-new*
       " has-g1=" (if (l-lookup *x1-g1* (l-nth *x1-c* 1)) 1 0)
       " has-g2=" (if (l-lookup *x1-g2* (l-nth *x1-c* 1)) 1 0) "\n")

;; 증명 + 독립 검사 + 반사실
(define *x1-p1* (lg-prove *x1-f* *x1-r* *x1-g1* 4000))
(define *x1-p2* (lg-prove *x1-f* *x1-r* *x1-g2* 4000))
(define *x1-chk1* (lg-check *x1-f* *x1-r* *x1-g1* (lg-proof-of *x1-p1*)))
(define *x1-chk2* (lg-check *x1-f* *x1-r* *x1-g2* (lg-proof-of *x1-p2*)))
(define *x1-idx2* (lg-why-rules (lg-proof-of *x1-p2*) (l-nth *x1-c* 1)))
(define *x1-ids2* (lg-why-facts (lg-proof-of *x1-p2*) *x1-f*))
;; 반사실: r0(이행)을 제거하면 g1 은 도출되지 않아야 한다.
(define *x1-cf* (lg-prove *x1-f* (list (l-nth *x1-r* 1)) *x1-g1* 4000))
(print "PROOF g1=" (if (lg-proved? *x1-p1*) 1 0) " g2=" (if (lg-proved? *x1-p2*) 1 0)
       " chk=" (if (and *x1-chk1* *x1-chk2*) 1 0)
       " rules2=" *x1-idx2* " facts2=" (lg-fact-ids *x1-ids2*)
       " cf-fail=" (if (lg-proved? *x1-cf*) 0 1) "\n")

;; 증명 → 표면 (증명된 결론을 실현하고 역파싱)
(define *x1-ps* (lg-proof-surface *x1-f* *x1-r* *x1-g2* 4000 *D*))
(define *x1-pss* (l-nth *x1-ps* 5))
(print "PROOF-SURFACE g2=" (pn-join (l-nth *x1-pss* 0)) " fg=" (if (l-nth *x1-pss* 1) 1 0)
       " lf=" (if (l-nth *x1-pss* 2) 1 0)
       " same=" (if (l-nth *x1-pss* 4) 1 0)
       " why-rules=" (l-nth *x1-ps* 3) " why-facts=" (l-nth *x1-ps* 4) "\n")

;; isa 사슬
(define *x1-if* (x1-isa-facts))
(define *x1-ir* (x1-isa-rules))
(define *x1-ic* (lg-close *x1-if* *x1-ir* 4000))
(define *x1-ip* (lg-prove *x1-if* *x1-ir* *x1-g3* 4000))
(define *x1-ichk* (lg-check *x1-if* *x1-ir* *x1-g3* (lg-proof-of *x1-ip*)))
(define *x1-irt* (lg-roundtrip *x1-g3* *D*))
(print "ISA derived=" (if (l-lookup *x1-g3* (l-nth *x1-ic* 1)) 1 0)
       " proof=" (if (lg-proved? *x1-ip*) 1 0) " chk=" (if *x1-ichk* 1 0)
       " toks=" (pn-join (l-nth *x1-irt* 0))
       " fg=" (if (l-nth *x1-irt* 1) 1 0) " lf=" (if (l-nth *x1-irt* 2) 1 0)
       " same=" (if (l-nth *x1-irt* 4) 1 0) "\n")
(print "END\n")