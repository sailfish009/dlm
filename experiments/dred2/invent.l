;;; 발명 탐색 비용: 후보 규칙 4개 평가 — 증분(d2) vs 전체 재폐쇄(l-close)
(define *atoms* (l-map l-fact-atom *kn-facts*))
(define *cands* (list
  (l-rule (l-atom 'p0 (list (l-var 'x) (l-var 'z))) (list (l-atom 'p0 (list (l-var 'x) (l-var 'y))) (l-atom 'p0 (list (l-var 'y) (l-var 'z)))))
  (l-rule (l-atom 'p1 (list (l-var 'x) (l-var 'z))) (list (l-atom 'p1 (list (l-var 'x) (l-var 'y))) (l-atom 'p1 (list (l-var 'y) (l-var 'z)))))
  (l-rule (l-atom 'p0 (list (l-var 'x) (l-var 'z))) (list (l-atom 'p1 (list (l-var 'x) (l-var 'y))) (l-atom 'p1 (list (l-var 'y) (l-var 'z)))))
  (l-rule (l-atom 'p1 (list (l-var 'x) (l-var 'z))) (list (l-atom 'p0 (list (l-var 'x) (l-var 'y))) (l-atom 'p0 (list (l-var 'y) (l-var 'z)))))))
(d2-full *atoms* (list))
(print "BASE atoms=" (l-len (d2-atoms)) "\n")
;; 전체 재폐쇄로 후보 4개 평가
(define-function bench-full (cs base n)
  (if (not (pair? cs)) n
    (bench-full (cdr cs) base (+ n (l-nth (l-close (dr-edb-facts (l-map l-fact-atom *kn-facts*) 0 ()) (l-append base (list (car cs))) 4000000) 2)))))
(print "FULL steps=" (bench-full *cands* (list) 0) "\n")
;; 증분: 후보 추가 → 평가 → 제거
(set *d2-work* 0)
(define-function bench-inc (cs i)
  (if (not (pair? cs)) *d2-work*
    (begin
      (d2-add-rule (concat-strings "c" (number->string i)) (car cs))
      (d2-del-rule (concat-strings "c" (number->string i)))
      (bench-inc (cdr cs) (+ i 1)))))
(print "INC work=" (bench-inc *cands* 0) "\n")
(print "END\n")
