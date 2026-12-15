;;; boundary.l — dlm 0.0487: 명령 경계 검증(과거 0104/0119 의 rejected107 규율).
;;; 원칙: 정상 입력의 반환값은 불변이고, 비정상 입력만 (rejected CODE) 로 바뀐다.
;;; Maru 에 예외 기구가 없으므로 선검증 후 태그 반환으로 처리한다.
;;; 0489: 단일 출처 — 코어 검증기에 위임한다(boundary.l 은 logic.l 뒤에 로드된다).
;;; 0488 감사에서 bd-list? 가 improper 리스트를 허용해 l-list? 와 판정이 달랐다.
(define-function bd-list? (x) (l-list? x))
(define-function bd-string? (x) (string? x))
(define-function bd-atom? (a) (l-atom? a))
(define-function bd-rule? (x) (l-rule? x))
;;; 관측/철회의 인자 단위는 문자열(엔티티) 또는 리스트(인자열)다. 심볼은 거부.
(define-function bd-item? (x) (or (string? x) (bd-list? x)))
(define-function bd-pair? (r)
  (and (pair? r) (pair? (cdr r)) (bd-item? (car r)) (bd-item? (car (cdr r)))))
;;; 명령별 검사. () = 통과.
(define-function bd-check (op r)
  (cond
    ((equal op 'observe)
     (if (bd-pair? r) () (list 'rejected 'observation)))
    ((equal op 'retract)
     (if (bd-pair? r) () (list 'rejected 'observation)))
    ((equal op 'holds)
     (if (and (pair? r) (bd-string? (car r)) (bd-list? (cdr r))) () (list 'rejected 'arity)))
    ((equal op 'has)
     (if (and (pair? r) (pair? (cdr r)) (pair? (cdr (cdr r)))
              (bd-string? (car r)) (bd-string? (car (cdr r))) (bd-string? (car (cdr (cdr r)))))
         () (list 'rejected 'arity)))
    ((equal op 'say)
     (if (and (pair? r) (bd-string? (car r)) (bd-list? (cdr r))) () (list 'rejected 'arity)))
    ((equal op 'save) (if (and (pair? r) (bd-string? (car r))) () (list 'rejected 'type)))
    ((equal op 'load) (if (and (pair? r) (bd-string? (car r))) () (list 'rejected 'type)))
    ((equal op 'retract-turn) (if (and (pair? r) (bd-string? (car r))) () (list 'rejected 'type)))
    ((equal op 'retract-rule) (if (and (pair? r) (bd-string? (car r))) () (list 'rejected 'type)))
    ((equal op 'ingest) (if (bd-pair? r) () (list 'rejected 'arity)))
    ((equal op 'read) (if (and (pair? r) (bd-string? (car r))) () (list 'rejected 'type)))
    ((equal op 'read-file) (if (and (pair? r) (bd-string? (car r))) () (list 'rejected 'type)))
    ((equal op 'https)
     (if (and (pair? r) (pair? (cdr r)) (pair? (cdr (cdr r))) (bd-string? (car (cdr (cdr r)))))
         () (list 'rejected 'arity)))
    ((equal op 'https-strip)
     (if (and (pair? r) (pair? (cdr r)) (pair? (cdr (cdr r))) (bd-string? (car (cdr (cdr r)))))
         () (list 'rejected 'arity)))
    ((or (equal op 'negs) (equal op 'status) (equal op 'close) (equal op 'round)) ())
    ((or (equal op 'negs-mode) (equal op 'neg-mode)) ())
    (true ())))
