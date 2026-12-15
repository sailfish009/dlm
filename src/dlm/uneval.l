;;; uneval.l — dlm 0.0484: (eval (un X)) == X 를 만족하는 폼 생성기.
;;; /research/uneval 의 핵심 아이디어만 이식한다. `#.` 리더와 순환/공유 보존은 이식하지 않는다
;;; (Maru 에 #. 문법이 없고, 상태는 acyclic 이며, 데이터 파일을 중첩 eval 로 실행하면 안 된다).
;;; 지원 범위: 쌍·심볼·()·문자열·숫자. 레코드/메모리블록은 범위 밖(그대로 두면 read-back 안전하지 않다).
(define-function un (x)
  (if (pair? x)
      (list 'cons (un (car x)) (un (cdr x)))
      (if (or (symbol? x) (equal x ())) (list 'quote x) x)))
