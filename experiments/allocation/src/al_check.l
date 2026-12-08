;;; al_check.l — 0421: 배분 축 실험의 Maru 독립 재계산.
;;;
;;; C 가 방출한 세계별 기록
;;;   (list (list E-64) (list 관측끝점...) (list 관측부호...) (list 선택mask8)
;;;         (list 참mask8) (list 관측간선id...))
;;; 만 읽어서 다시 계산한다:
;;;   pe        선택 mask 로 예측한 T 와 참 T 의 불일치(64 순서쌍, al-axis 가 끝점 결정)
;;;   cons_viol 선택 mask 가 관측과 모순되는 세계 수
;;;   dups      관측 간선 id 의 중복 수(0 이어야 한다 — 0421 C2 샘플러 버그 감시)
;;; C 원장(al-expect = (pe cons_viol dups)) 과 일치하면 AL-PARITY-PASS.
;;;
;;; Maru 함정: 정수 0 은 truthy → 모든 비교는 (= 1 x).

(define-function al-nth (xs i) (if (= i 0) (car xs) (al-nth (cdr xs) (- i 1))))
(define-function al-len (xs) (if (not (pair? xs)) 0 (+ 1 (al-len (cdr xs)))))
(define-function al-bit (xs i) (if (= 1 (al-nth xs i)) 1 0))

;; 관측 일관성 위반 수
(define-function al-viol (srcs negs mask n)
  (if (not (pair? srcs)) n
    (let ((b (al-bit mask (car srcs))) (s (car negs)))
      (al-viol (cdr srcs) (cdr negs) mask
               (if (= b (if (= 1 s) 1 0)) n (+ n 1))))))

;; 64 순서쌍 불일치
(define-function al-pe-row (adj mask tru x y n)
  (if (= y 8) n
    (let* ((i (+ (* x 8) y))
           (ax (if (= 1 al-axis) y x))
           (e (al-bit adj i))
           (mb (al-bit mask ax))
           (tb (al-bit tru ax))
           (pred (if (= 1 e) (if (= 1 mb) 0 1) 0))
           (tr   (if (= 1 e) (if (= 1 tb) 0 1) 0)))
      (al-pe-row adj mask tru x (+ y 1) (if (= pred tr) n (+ n 1))))))

(define-function al-pe (adj mask tru x n)
  (if (= x 8) n (al-pe adj mask tru (+ x 1) (al-pe-row adj mask tru x 0 n))))

;; 관측 간선 id 중복
(define-function al-in (x xs)
  (if (not (pair? xs)) 0 (if (= x (car xs)) 1 (al-in x (cdr xs)))))

(define-function al-dups (eids seen n)
  (if (not (pair? eids)) n
    (let ((e (car eids)))
      (if (= 1 (al-in e seen))
          (al-dups (cdr eids) seen (+ n 1))
          (al-dups (cdr eids) (cons e seen) n)))))

(define-function al-negcount (negs n)
  (if (not (pair? negs)) n (al-negcount (cdr negs) (if (= 1 (car negs)) (+ n 1) n))))

(define-function al-run (ws pe vio dups dirs i)
  (if (not (pair? ws))
      (begin
        (print "AL-MARU worlds=" i " pe=" pe " cons_viol=" vio " dups=" dups
               " dir_max_cases=" dirs "\n")
        (if (and (= pe (al-nth al-expect 0)) (= vio (al-nth al-expect 1))
                 (= dups (al-nth al-expect 2)))
            (print "AL-PARITY-PASS\n")
            (print "AL-PARITY-FAIL\n")))
    (let* ((w (car ws))
           (adj (al-nth w 0))
           (srcs (al-nth w 1))
           (negs (al-nth w 2))
           (mask (al-nth w 3))
           (tru (al-nth w 4))
           (eids (al-nth w 5))
           (m (al-len srcs))
           (nn (al-negcount negs 0)))
      (al-run (cdr ws)
              (+ pe (al-pe adj mask tru 0 0))
              (+ vio (al-viol srcs negs mask 0))
              (+ dups (al-dups eids () 0))
              (+ dirs (if (>= (* 2 nn) m) 1 0))
              (+ i 1)))))

(al-run al-worlds 0 0 0 0 0)