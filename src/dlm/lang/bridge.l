;;; bridge.l — 언어층(비신뢰) ↔ dlm 커널(진리·추론) 경계 계약.
;;;
;;; 방향:
;;;   문장/의미항 → pn-atoms → (atom pred args) → l-fact/l-rule → l-close/p-prove
;;;   커널 결론 + 증명 → pn-realize → 표면 토큰 → fg/lf 판정 → pn-shallow → 같은 원자
;;;
;;; 이 파일은 meowdlm horn.l 을 쓰지 않는다. 폐쇄·증명은 dlm infer.l/proof.l 만 쓴다.
;;; 언어층은 실패 시 빈 리스트(=기권)를 돌려주고, 커널은 원자만 신뢰한다.

;; ---------- 의미항 구성(실험 픽스처용, 파서와 독립) ----------
(define-function lg-sem-tr (s v o) (list 'clause (list 'np s) (list 'vp v (list 'np o))))
(define-function lg-sem-intr (s v) (list 'clause (list 'np s) (list 'vp v)))
(define-function lg-sem-cop (s adj) (list 'clause (list 'np s) (list 'vp "is" (list 'comp adj))))

;; ---------- 의미항 → 원자 (nm/pname 경유) ----------
(define-function lg-named (sem) (pn-atoms sem))
(define-function lg-name1 (sem)
  (let ((as (pn-atoms sem))) (if (pair? as) (car as) ())))
(define-function lg-atom (p args) (l-atom p args))

;; ---------- 원자 → 커널 사실/규칙 ----------
(define-function lg-fact (id atom) (l-fact id atom))
(define-function lg-rule (head body) (l-rule head body))
(define-function lg-close (facts rules budget) (l-close facts rules budget))
(define-function lg-new-count (facts closed)
  (- (l-len (l-nth closed 1)) (l-len facts)))

;; ---------- 커널 증명 ----------
(define-function lg-prove (facts rules goal budget) (p-prove facts rules goal budget))
(define-function lg-proof-of (r) (l-nth r 2))
(define-function lg-proved? (r) (equal (l-nth r 1) 'proof))
(define-function lg-check (facts rules goal proof) (p-proof-check facts rules goal proof))
(define-function lg-why-rules (proof table) (p-proof-rule-indices proof table))
(define-function lg-why-facts (proof facts) (p-used-facts proof facts))
(define-function lg-fact-ids (fs)
  (if (not (pair? fs)) () (cons (l-fact-id (car fs)) (lg-fact-ids (cdr fs)))))

;; ---------- 원자 → 표면 → 두 판정기 → 역파싱 ----------
(define-function lg-realize (a) (pn-realize a))
(define-function lg-accept? (toks decl)
  (and (pair? toks) (fg-accept-gen toks decl) (car (lf-check toks))))
(define-function lg-parse (toks) (pn-shallow toks))
(define-function lg-same? (a b)
  (and (pair? a) (pair? b) (equal (l-atom-key a) (l-atom-key b))))
(define-function lg-roundtrip (a decl)
  (let* ((toks (pn-realize a))
         (fg (if (pair? toks) (fg-accept-gen toks decl) false))
         (lf (if (pair? toks) (car (lf-check toks)) false))
         (back (if (pair? toks) (pn-shallow toks) ()))
         (same (if (pair? back) (lg-same? a (car back)) false)))
    (list toks fg lf back same)))

;; ---------- 증명 → 표면(증명 기반 실현) ----------
;; 커널이 증명한 결론을 실현하고, 역파싱이 같은 원자로 돌아오는지 본다.
;; 설명(왜)은 증명 트리의 규칙 인덱스와 사용 사실 id 로만 만든다(생성 모델 없음).
(define-function lg-proof-surface (facts rules goal budget decl)
  (let* ((r (p-prove facts rules goal budget))
         (ok (equal (l-nth r 1) 'proof))
         (proof (l-nth r 2))
         (chk (if ok (p-proof-check facts rules goal proof) false))
         (table (p-close facts rules budget)))
    (list ok proof chk
          (if ok (p-proof-rule-indices proof table) ())
          (if ok (lg-fact-ids (p-used-facts proof facts)) ())
          (if ok (lg-roundtrip goal decl) ()))))