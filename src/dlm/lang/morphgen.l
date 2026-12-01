;;; morphgen.l — 수(plural) 형태 규칙 일반화 + eq(동치) 결합 + 붕괴/과병합 대조 (G4).
;;;
;;; 기존 eq.l/nl 의 동치표는 3쌍(cats/dogs/boxes) 손 표다. 여기서는 형태 규칙으로
;;; 복수→단수를 생성하고, 그 결과를 *pn-norm*(명명 정규화)에 넣어 원자 상수를 일반화한다.
;;; 항상 세 대조 팔을 함께 측정한다:
;;;   hand     : 손 표 3쌍(기존)
;;;   morph    : 형태 규칙(불규칙 + -ies/-ves/-es/-s 가드 + 단수 예외)
;;;   naive    : 무조건 끝 s 제거(과잉 병합)
;;;   collapse : 모든 복수 → "thing"(붕괴)
;;;
;;; 선행 조건: logic.l, morph.l(m-sfx?/m-chs/m-len), conversion.l(list->string), pname.l.

;; ---------- 문자열 ----------
(define *mg-pairs* ())
(define *mg-eq* 0)
(define *mg-mode* "pairs")
(define *mg-arm* 0)
(define *mg-controls* ())
(define *mg-phrases* ())

(define-function mg-take (xs n) (if (= n 0) () (cons (car xs) (mg-take (cdr xs) (- n 1)))))
(define-function mg-str (cs) (list->string cs))
(define-function mg-cut (s n) (mg-str (mg-take (m-chs s 0 (string-length s)) n)))
(define-function mg-app (s suf) (concat-strings s suf))
(define-function mg-len (s) (string-length s))

;; ---------- 표 ----------
;; 불규칙 복수 → 단수
(define *mg-irr* (list
  (list "mice" "mouse") (list "teeth" "tooth") (list "feet" "foot")
  (list "children" "child") (list "people" "person") (list "men" "man")
  (list "women" "woman") (list "leaves" "leaf") (list "knives" "knife")
  (list "lives" "life") (list "wives" "wife") (list "wolves" "wolf")
  (list "halves" "half") (list "shelves" "shelf") (list "potatoes" "potato")
  (list "tomatoes" "tomato") (list "heroes" "hero") (list "echoes" "echo")
  (list "buses" "bus") (list "gases" "gas") (list "lenses" "lens")))
;; 단수인데 -s 로 끝나 형태 규칙이 오인하는 단어(예외)
(define *mg-singulars* (list "news" "means" "series" "species" "physics" "mathematics" "lens"))

(define-function mg-assoc (k rows)
  (if (not (pair? rows)) ()   (if (equal k (car (car rows))) (car rows) (mg-assoc k (cdr rows)))))
(define-function mg-member? (x xs)
  (if (not (pair? xs)) false (if (equal x (car xs)) true (mg-member? x (cdr xs)))))

;; ---------- 규칙 ----------
;; 반환: 단수 문자열, 또는 "" (복수 아님/불명)
(define-function mg-sing (w)
  (let ((n (mg-len w)) (r (mg-assoc w *mg-irr*)))
    (cond
      ((pair? r) (car (cdr r)))
      ((mg-member? w *mg-singulars*) "")
      ((and (m-sfx? w (list 105 101 115)) (> n 3))              ; ies → y
       (mg-app (mg-cut w (- n 3)) "y"))
      ((and (m-sfx? w (list 118 101 115)) (> n 3))              ; ves → f
       (mg-app (mg-cut w (- n 3)) "f"))
      ((and (m-sfx? w (list 101 115)) (> n 3))                  ; es
       (let ((b2 (mg-cut w (- n 2))))
         (if (or (m-sfx? b2 (list 115)) (m-sfx? b2 (list 120))
                 (m-sfx? b2 (list 122)) (m-sfx? b2 (list 104))
                 (m-sfx? b2 (list 111)))
           b2
           (mg-cut w (- n 1)))))
      ((and (m-sfx? w (list 115)) (> n 3)
            (not (m-sfx? w (list 115 115)))                      ; ss 제외
            (not (m-sfx? w (list 117 115)))                      ; us 제외
            (not (m-sfx? w (list 105 115))))                     ; is 제외
       (mg-cut w (- n 1)))
      (else ""))))

;; 대조 팔
(define-function mg-hand (w)
  (let ((r (pn-assoc1 w (list (list "cats" "cat") (list "dogs" "dog") (list "boxes" "box")))))
    (if (pair? r) (car (cdr r)) w)))
(define-function mg-naive (w)
  (if (and (m-sfx? w (list 115)) (> (mg-len w) 3)) (mg-cut w (- (mg-len w) 1)) ""))
(define-function mg-collapse (w) (if (equal (mg-sing w) "") "" "thing"))

;; ---------- 측정 ----------
(define-function mg-pairs (i ps fun acc)
  (if (not (pair? ps)) acc
    (let* ((p (car ps)) (pl (car p)) (sg (car (cdr p))) (got (fun pl)))
      (mg-pairs (+ i 1) (cdr ps) fun (+ acc (if (equal got sg) 1 0))))))

(define-function mg-pairs-show (i ps acc)
  (if (not (pair? ps)) acc
    (let* ((p (car ps)) (pl (car p)) (sg (car (cdr p))) (got (mg-sing pl)))
      (print "MGP " i "|" got "|" sg "|" (if (equal got sg) 1 0) "\n")
      (mg-pairs-show (+ i 1) (cdr ps) (+ acc (if (equal got sg) 1 0))))))

(define-function mg-controls (i cs fun acc)
  (if (not (pair? cs)) acc
    (let ((got (fun (car cs))))
      (mg-controls (+ i 1) (cdr cs) fun (+ acc (if (equal got "") 1 0))))))

(define-function mg-controls-show (i cs acc)
  (if (not (pair? cs)) acc
    (let ((got (mg-sing (car cs))))
      (print "MGC " i "|" got "|" (if (equal got "") 1 0) "\n")
      (mg-controls-show (+ i 1) (cdr cs) (+ acc (if (equal got "") 1 0))))))

;; eq 결합: 명명 정규화표를 팔별로 세팅하고 12구를 채점
(define-function mg-phrase (p)
  (let ((s (car p)) (o (car (cdr p))))
    (list 'clause (list 'np s) (list 'vp "chase" (list 'np o)))))

(define-function mg-norm-of (pairs acc)
  (if (not (pair? pairs)) acc
    (mg-norm-of (cdr pairs) (cons (list (car (car pairs)) (car (cdr (car pairs)))) acc))))

(define-function mg-eqn (arm i ps acc)
  (if (not (pair? ps)) acc
    (let* ((p (car ps)) (s (car p)) (o (car (cdr p)))
           (a (lg-name1 (mg-phrase p)))
           (e (l-atom 'chase (list (mg-sing s) (mg-sing o))))
           (ok (and (pair? a) (lg-same? a e))))
        (if (= arm 1) (print "EQP " s "|" o "|" (if ok 1 0) "\n"))
      (mg-eqn arm (+ i 1) (cdr ps) (+ acc (if ok 1 0))))))

(define-function mg-set-norm (pairs on)
  (set *pn-norm* (if on (mg-norm-of pairs ()) ()))
  (set *pn-norm-on* (if on 1 0)) 0)

;; 팔 상태는 실행 전에 arm 파일이 정한다(프로세스당 한 팔 = 결정적).
(define-function mg-norm-of-arm (arm)
  (cond ((= arm 0) (list (list "cats" "cat") (list "dogs" "dog") (list "boxes" "box")))
        ((= arm 1) (mg-norm-of *mg-pairs* ()))
        ((= arm 2) ())
        (else (list (list "cats" "thing") (list "dogs" "thing") (list "boxes" "thing")))))

(define-function mg-main-pairs ()
  (let ((pairs *mg-pairs*) (ctrls *mg-controls*))
    (print "MORPH pairs=" (l-len pairs) " controls=" (l-len ctrls) "\n")
    (let ((h (mg-pairs 0 pairs mg-hand 0))
          (n (mg-pairs 0 pairs mg-naive 0))
          (c (mg-pairs 0 pairs mg-collapse 0))
          (hc (mg-controls 0 ctrls mg-hand 0))
          (nc (mg-controls 0 ctrls mg-naive 0))
          (cc (mg-controls 0 ctrls mg-collapse 0))
          (m (mg-pairs-show 0 pairs 0))
          (mc (mg-controls-show 0 ctrls 0)))
      (print "ARMS pairs hand=" h " morph=" m " naive=" n " collapse=" c "\n")
      (print "ARMS controls hand=" hc " morph=" mc " naive=" nc " collapse=" cc "\n")))
  (print "END\n"))

(define-function mg-main-eq ()
  (let ((phr *mg-phrases*))
    ;; 정규화표를 먼저 세팅한 뒤 한 번만 채점한다(팔별 프로세스).
    (set *pn-norm* (mg-norm-of-arm *mg-arm*))
    (set *pn-norm-on* 1)
    (set *mg-eq* (mg-eqn *mg-arm* 0 phr 0))
    (print "EQ " *mg-arm* " " *mg-eq* "/" (l-len phr) "\n"))
  (print "END\n"))

(define-function mg-main ()
  (if (equal *mg-mode* "eq") (mg-main-eq) (mg-main-pairs)))
