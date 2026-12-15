;;; 0485: 증명 의존성 감사
(define A1 (l-atom 'can (list "alice" "read" "report")))
(define A2 (l-atom 'can (list "bob" "read" "report")))
(define AF (list (l-fact "f0" A1) (l-fact "f1" A2)))
(define OBS (list "f0" "f1"))
;; (a) 0482 일반화 규칙: mt0(합성)에 의존
(define P-GEN (list (list 'memorize AF) (list 'lg (list A1 A2))))
(define TH-G (meta-run P-GEN (meta-theory () ())))
(define QC (deduce-query (meta-facts TH-G) (meta-rules TH-G) (l-atom 'can (list "carol" "read" "report")) 20000))
(emit "AU-DEPS-GEN" (p-deps (car (cdr QC)) ()))
(emit "AU-GEN-AUDIT" (audit? (car (cdr QC)) OBS))
(emit "AU-GEN-CERT" (deduce-proved (meta-facts TH-G) (meta-rules TH-G) (l-atom 'can (list "carol" "read" "report")) 20000))
;; (b) 암기 이론: f0 에 의존 -> 관측 부분집합
(define QM (deduce-query AF () A1 20000))
(emit "AU-DEPS-MEM" (p-deps (car (cdr QM)) ()))
(emit "AU-MEM-AUDIT" (audit? (car (cdr QM)) OBS))
;; (c) 관측을 좁히면 같은 증명도 감사 실패
(emit "AU-NARROW" (audit? (car (cdr QM)) (list "f1")))
