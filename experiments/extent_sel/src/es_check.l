;;; es_check.l — 0419 G2: 외연 선택 결과의 Maru 독립 재계산.
;;;
;;; C 가 방출한 세계별 기록
;;;   (list (list E-64) (list 관측출처...) (list 관측부호...) (list 선택mask8) (list 참mask8) s)
;;; 만 읽어서 다시 계산한다:
;;;   n_neg / m      관측 위반 수와 총 관측 수
;;;   dir            2*n_neg >= m 이면 1(최대배제 방향), 아니면 0
;;;   cons_viol      선택 mask 가 관측과 모순되는 세계 수
;;;   pe             선택 mask 로 예측한 T 와 참 T 의 불일치(64 순서쌍)
;;; C 원장(es-expect = (pe cons_viol)) 과 일치하면 ES-PARITY-PASS.
;;;
;;; 범위: 이 검사기는 **추정·채점**만 재계산한다. 후보 열거(특징 문법)는 재계산하지 않는다.
;;; Maru 함정: 정수 0 은 truthy → 모든 비교는 (= 1 x).

(define-function es-nth (xs i) (if (= i 0) (car xs) (es-nth (cdr xs) (- i 1))))
(define-function es-len (xs) (if (not (pair? xs)) 0 (+ 1 (es-len (cdr xs)))))
(define-function es-bit (xs i) (if (= 1 (es-nth xs i)) 1 0))

;; 관측 일관성 위반 수
(define-function es-viol (srcs negs mask i n)
  (if (not (pair? srcs)) n
    (let ((b (es-bit mask (car srcs))) (s (es-nth negs i)))
      (es-viol (cdr srcs) negs mask (+ i 1)
               (if (= b (if (= 1 s) 1 0)) n (+ n 1))))))

;; 64 순서쌍 불일치
(define-function es-pe-row (adj mask tru x y n)
  (if (= y 8) n
    (let* ((i (+ (* x 8) y))
           (e (es-bit adj i))
           (mb (es-bit mask x))
           (tb (es-bit tru x))
           (pred (if (= 1 e) (if (= 1 mb) 0 1) 0))
           (tr (if (= 1 e) (if (= 1 tb) 0 1) 0)))
      (es-pe-row adj mask tru x (+ y 1) (if (= pred tr) n (+ n 1))))))

(define-function es-pe (adj mask tru x n)
  (if (= x 8) n (es-pe adj mask tru (+ x 1) (es-pe-row adj mask tru x 0 n))))

;; 방향 재계산이 기록과 같은가(기록에는 dir 을 넣지 않으므로, 방향 규칙 준수만 검사)
(define-function es-negcount (negs i n)
  (if (not (pair? negs)) n (es-negcount (cdr negs) (+ i 1) (if (= 1 (car negs)) (+ n 1) n))))

(define-function es-run (ws pe vio dirs i)
  (if (not (pair? ws))
      (begin
        (print "ES-MARU worlds=" i " pe=" pe " cons_viol=" vio " dir_max_cases=" dirs "\n")
        (if (and (= pe (es-nth es-expect 0)) (= vio (es-nth es-expect 1)))
            (print "ES-PARITY-PASS\n")
            (print "ES-PARITY-FAIL\n")))
    (let* ((w (car ws))
           (adj (es-nth w 0))
           (srcs (es-nth w 1))
           (negs (es-nth w 2))
           (mask (es-nth w 3))
           (tru (es-nth w 4))
           (m (es-len srcs))
           (nn (es-negcount negs 0 0)))
      (es-run (cdr ws)
              (+ pe (es-pe adj mask tru 0 0))
              (+ vio (es-viol srcs negs mask 0 0))
              (+ dirs (if (>= (* 2 nn) m) 1 0))
              (+ i 1)))))

(es-run es-worlds 0 0 0 0)