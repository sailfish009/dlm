;;; pname.l — P-NAME-1 부품: 의미항(clause) → 원자(atom) 명명층, 원자 → 표면 실현, 얕은 역파서
;;;
;;; 원자 형식은 dlm 0.0284 커널의 것을 그대로 쓴다: (atom pred (arg ...))  [logic.l l-atom]
;;; 술어 시드표 *pn-verb* / *pn-pred*, 동치표 *pn-norm* 이 이 실험의 학습 대상 부품이다.
;;; 정의 순서 원칙: Maru 는 사용 전 정의를 요구한다(유틸 → 표 → 명명 → 실현 → 역파서).

;; ---------- 유틸 ----------
(define-function pn-nth (xs n) (if (= n 0) (car xs) (pn-nth (cdr xs) (- n 1))))
(define-function pn-len-a (xs a) (if (pair? xs) (pn-len-a (cdr xs) (+ a 1)) a))
(define-function pn-len (xs) (pn-len-a xs 0))
(define-function pn-last (xs) (if (pair? (cdr xs)) (pn-last (cdr xs)) (car xs)))
(define-function pn-app (a b) (if (pair? a) (cons (car a) (pn-app (cdr a) b)) b))
(define-function pn-rev-a (xs acc) (if (pair? xs) (pn-rev-a (cdr xs) (cons (car xs) acc)) acc))
(define-function pn-rev (xs) (pn-rev-a xs ()))
(define-function pn-drop (xs n) (if (= n 0) xs (if (pair? xs) (pn-drop (cdr xs) (- n 1)) ())))
(define-function pn-join (ws)
  (if (not (pair? ws)) ""
    (if (pair? (cdr ws)) (concat-strings (car ws) (concat-strings " " (pn-join (cdr ws))))
      (car ws))))

;; ---------- 표 (시드) ----------
;; 술어 시드: 표면 동사 → (pred valence)
(define *pn-verb* (list
  (list "chases" 'chase "tr") (list "chase" 'chase "tr")
  (list "sleeps" 'sleep "intr") (list "sleep" 'sleep "intr")
  (list "eats" 'eat "tr") (list "eat" 'eat "tr")))

;; 실현용: pred → (3sg bare)
(define *pn-pred* (list
  (list 'chase "chases" "chase")
  (list 'sleep "sleeps" "sleep")
  (list 'eat "eats" "eat")))

;; 동치표(정규화): 표면 복수 → 단수 상수. arm A1(*pn-norm-on*=1) 에서만 켠다.
(define *pn-norm* (list (list "cats" "cat") (list "dogs" "dog") (list "boxes" "box")))
;; A3 감도 대조: 일부러 틀린 병합(dogs → cat). 잘못된 동치가 게이트에 걸리는지 본다.
(define *pn-norm-bad* (list (list "cats" "cat") (list "dogs" "cat") (list "boxes" "box")))
(define *pn-norm-on* 0)

(define *pn-scramble* 0)
(define *pn-ana* 0)   ; 1 = 대명사 인자를 ana 로 해소/기권
(define *pn-s3* 0)    ; 1 = S3 질의 패러프레이즈 3팔 실행
(define *pn-perm* (list (list 'chase 'eat) (list 'eat 'sleep) (list 'sleep 'chase)
                        (list 'isa 'prop) (list 'prop 'isa) (list 'loc 'prop)))

;; ---------- 표 접근 ----------
(define-function pn-assoc1 (k rows)
  (if (not (pair? rows)) () (if (equal k (car (car rows))) (car rows) (pn-assoc1 k (cdr rows)))))
(define-function pn-verb-row (w) (pn-assoc1 w *pn-verb*))
(define-function pn-pred-row (p) (pn-assoc1 p *pn-pred*))
(define-function pn-perm-of (p)
  (if (= *pn-scramble* 0) p
    (let ((r (pn-assoc1 p *pn-perm*))) (if (pair? r) (car (cdr r)) p))))
(define-function pn-pred-word (p) (car (cdr (pn-pred-row p))))
(define-function pn-norm (w)
  (if (= *pn-norm-on* 0) w
    (let ((r (pn-assoc1 w (if (= *pn-norm-on* 2) *pn-norm-bad* *pn-norm*))))
      (if (pair? r) (car (cdr r)) w))))

;; ---------- 의미항 → 원자 ----------
(define-function pn-head (np)
  (if (equal (car np) 'np) (pn-last np) np))
(define-function pn-const (w) (pn-norm w))
(define-function pn-cop-word (s w)
  (let ((e (lf-entry w)))
    (if (not (pair? e)) ()
      (if (equal (lf-cat e) "A") (list (l-atom 'prop (list s w)))
        (if (equal (lf-cat e) "PREP") (list (l-atom 'loc (list s w))) ())))))
(define-function pn-cop-atoms (s comp)
  (cond ((not (pair? comp)) (if (string? comp) (pn-cop-word s comp) ()))
        ((equal (car comp) 'comp) (pn-cop-atoms s (car (cdr comp))))
        ((equal (car comp) 'np) (list (l-atom 'isa (list s (pn-const (pn-head comp))))))
        (else (pn-cop-word s (car comp)))))

(define-function pn-cop? (v) (let ((e (lf-entry v))) (if (pair? e) (equal (lf-cat e) "COP") false)))
(define-function pn-vp-atoms (s vp)
  (let ((v (car (cdr vp))) (rest (cdr (cdr vp))))
    (if (pn-cop? v) (if (pair? rest) (pn-cop-atoms s (car rest)) ())
      (let ((row (pn-verb-row v)))
        (if (not (pair? row)) ()
          (let ((p (pn-nth row 1)) (val (pn-nth row 2)))
            (if (equal val "tr")
              (if (pair? rest) (list (l-atom p (list s (pn-const (pn-head (car rest)))))) ())
              (list (l-atom p (list s))))))))))

(define-function pn-atoms (sem)
  (if (not (pair? sem)) ()
    (if (equal (car sem) 'clause)
      (let ((s (pn-const (pn-head (car (cdr sem))))) (vp (car (cdr (cdr sem)))))
        (pn-vp-atoms s vp))
      ())))

;; ---------- 원자 → 표면 실현 ----------
(define-function pn-lexnum (c) (let ((e (lf-entry c))) (if (pair? e) (lf-num e) 0)))
(define-function pn-lexperson (c) (let ((e (lf-entry c))) (if (pair? e) (lf-person e) 3)))
(define-function pn-pron? (c) (let ((e (lf-entry c))) (if (pair? e) (equal (lf-cat e) "PRON") false)))
(define-function pn-bare? (c)
  (if (pn-pron? c) (if (or (= (pn-lexperson c) 1) (= (pn-lexperson c) 2)) true (= (pn-lexnum c) 1))
    (= (pn-lexnum c) 1)))
(define-function pn-det (c) (if (= (pn-lexnum c) 1) "the" "a"))
(define-function pn-np-toks (c) (if (pn-pron? c) (list c) (list (pn-det c) c)))
(define-function pn-vword (p subj)
  (let* ((row (pn-pred-row p)) (sg (pn-nth row 1)) (pl (pn-nth row 2)))
    (if (pn-bare? subj) pl sg)))
(define-function pn-real-cop (subjc comp)
  (pn-app (pn-np-toks subjc) (cons (if (pn-bare? subjc) "are" "is") comp)))
(define-function pn-realize (a)
  (let ((p (pn-perm-of (l-pred a))) (args (l-args a)))
    (cond ((not (pair? args)) ())
          ((equal p 'isa) (if (< (pn-len args) 2) () (pn-real-cop (car args) (pn-np-toks (pn-nth args 1)))))
          ((equal p 'prop) (pn-real-cop (car args) (list (pn-nth args 1))))
          ((equal p 'loc) (pn-real-cop (car args) (list (pn-nth args 1))))
          (else (let ((row (pn-pred-row p)))
                  (if (not (pair? row)) ()
                    (pn-app (pn-np-toks (car args))
                            (cons (pn-vword p (car args))
                                  (if (pair? (cdr args))
                                    (pn-np-toks (pn-nth args 1)) ())))))))))

;; ---------- 표면 → 원자 (얕은 역파서, 독립 구현) ----------
(define-function pn-sh-cop (s rest)
  (if (not (pair? rest)) ()
    (let ((e (lf-entry (car rest))))
      (if (not (pair? e)) ()
        (if (equal (lf-cat e) "A") (list (l-atom 'prop (list s (car rest))))
          (if (equal (lf-cat e) "PREP") (list (l-atom 'loc (list s (car rest))))
            (if (and (pair? (cdr rest)) (equal (lf-cat e) "DET"))
              (list (l-atom 'isa (list s (pn-const (pn-nth rest 1))))) ())))))))
(define-function pn-sh-obj (rest)
  (if (not (pair? rest)) ()
    (if (pn-pron? (car rest)) (pn-const (car rest))
      (if (pair? (cdr rest)) (pn-const (pn-nth rest 1)) ()))))
(define-function pn-sh-verb (s vw rest)
  (let ((e (lf-entry vw)))
    (if (not (pair? e)) ()
      (if (equal (lf-cat e) "COP") (pn-sh-cop s rest)
        (let ((row (pn-verb-row vw)))
          (if (not (pair? row)) ()
            (if (equal (pn-nth row 2) "tr")
              (let ((o (pn-sh-obj rest))) (if o (list (l-atom (pn-nth row 1) (list s o))) ()))
              (list (l-atom (pn-nth row 1) (list s))))))))))
(define-function pn-shallow (toks)
  (if (not (pair? toks)) ()
    (let ((h (lf-entry (car toks))))
      (if (not (pair? h)) ()
        (if (equal (lf-cat h) "PRON")
          (if (pair? (cdr toks)) (pn-sh-verb (car toks) (pn-nth toks 1) (pn-drop toks 2) ) ())
          (if (pair? (cdr (cdr toks))) (pn-sh-verb (pn-nth toks 1) (pn-nth toks 2) (pn-drop toks 3)) ()))))))

;; ---------- 왕복 ----------
(define-function pn-rt (a)
  (let* ((toks (pn-realize a)) (back (if (pair? toks) (pn-shallow toks) ())))
    (list toks back (if (pair? back) (equal (l-atom-key a) (l-atom-key (car back))) false))))