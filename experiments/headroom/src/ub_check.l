;;; ub_check.l — 0422b: 미지 축·이항 실험의 Maru 독립 재계산.
;;;
;;; C 가 방출한 세계별 기록
;;;   (list (list 관측x...) (list 관측y...) (list 관측부호...) (list 예측차단쌍) (list 정답차단쌍))
;;; 만 읽어서 다시 계산한다(비트·mod 없이 리스트 membership 만 사용):
;;;   cons_viol  선택 가설이 관측과 모순되는 수 (0 이어야)
;;;   pe         예측 차단쌍 집합과 정답 차단쌍 집합의 대칭차 크기
;;; C 원장(ub-expect = (cons_viol pe)) 과 일치하면 UB-PARITY-PASS.
;;;
;;; Maru 함정: 정수 0 은 truthy → 모든 비교는 (= 1 x).

(define-function ub-len (xs) (if (not (pair? xs)) 0 (+ 1 (ub-len (cdr xs)))))
(define-function ub-nth (xs i) (if (= i 0) (car xs) (ub-nth (cdr xs) (- i 1))))

;; 문자열 "x_y" 를 만든다(차단쌍 목록의 원소 비교용)
(define-function ub-key (x y) (concat-strings (number->string x) "_" (number->string y)))

(define-function ub-member (k xs)
  (if (not (pair? xs)) 0 (if (equal k (car xs)) 1 (ub-member k (cdr xs)))))

;; 관측 일관성: 선택 가설이 각 관측의 부호와 맞는가
(define-function ub-viol (xs ys negs preds i n)
  (if (not (pair? xs)) n
    (let ((k (ub-key (car xs) (car ys)))
          (s (if (= 1 (car negs)) 1 0))
          (b (if (= 1 (ub-member (ub-key (car xs) (car ys)) preds)) 1 0)))
      (ub-viol (cdr xs) (cdr ys) (cdr negs) preds (+ i 1) (if (= b s) n (+ n 1))))))

;; 대칭차 크기
(define-function ub-count-miss (ks other i n)
  (if (not (pair? ks)) n
    (ub-count-miss (cdr ks) other (+ i 1) (if (= 1 (ub-member (car ks) other)) n (+ n 1)))))

(define-function ub-pe (preds truth)
  (+ (ub-count-miss preds truth 0 0) (ub-count-miss truth preds 0 0)))

;; 관측 (x,y) 쌍 중복 수(0 이어야 한다) — 0422b 리뷰 P3
(define-function ub-dups (xs ys seen n)
  (if (not (pair? xs)) n
    (let ((k (ub-key (car xs) (car ys))))
      (if (= 1 (ub-member k seen))
          (ub-dups (cdr xs) (cdr ys) seen (+ n 1))
          (ub-dups (cdr xs) (cdr ys) (cons k seen) n)))))

(define-function ub-run (ws viol pe dups i)
  (if (not (pair? ws))
      (begin
        (print "UB-MARU worlds=" i " cons_viol=" viol " pe=" pe " dups=" dups "\n")
        (if (and (= viol (ub-nth ub-expect 0)) (= pe (ub-nth ub-expect 1)) (= dups (ub-nth ub-expect 2)))
            (print "UB-PARITY-PASS\n")
            (print "UB-PARITY-FAIL\n")))
    (let* ((w (car ws))
           (xs (ub-nth w 0)) (ys (ub-nth w 1)) (negs (ub-nth w 2))
           (preds (ub-nth w 3)) (truth (ub-nth w 4)))
      (ub-run (cdr ws)
              (+ viol (ub-viol xs ys negs preds 0 0))
              (+ pe (ub-pe preds truth))
              (+ dups (ub-dups xs ys () 0))
              (+ i 1)))))

(ub-run ub-worlds 0 0 0 0)