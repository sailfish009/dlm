;;; truthy_probe.l — Maru 의 참 판정 트랩 고정 프로브.
;;; Maru 는 정수 0 을 참으로 평가한다(실측: (if 0 "T" "F") -> T). 그래서 폐포 조건식을
;;; if 에 직접 넘기면 "몸체 미유도" 분기가 실행되어 헤드를 오도출한다.
;;; 이 프로브는 구 방식(DERIVED)과 신 방식(NO)의 차이를 매 실행 출력한다.
(define known (list 0))
(define-function m? (x l) (if (pair? l) (if (= x (car l)) 1 (m? x (cdr l))) 0))
(print "TRUTHY-PROBE old_style=" (if (if (= 1 (m? 9 known)) 1 0) "DERIVED" "NO") "\n")
(print "TRUTHY-PROBE new_style=" (if (= 1 (if (= 1 (m? 9 known)) 1 0)) "DERIVED" "NO") "\n")
(print "TRUTHY-PROBE if0=" (if 0 "TRUTHY" "FALSY") "\n")
