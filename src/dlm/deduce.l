;;; deduce.l — dlm 0.0474: Shen defprolog 스타일 절 표면 + DLM 계약(예산/계층화/증명서).
;;; 새 추론기를 만들지 않는다: 이미 있는 커널(logic.l/proof.l/neg.l)에 계약을 씌운다.
;;; 결과 프로토콜(0472 와 동일한 3치):
;;;   (ok proof)      증명을 찾았고, 요청 시 p-proof-check 로 독립 재검한다
;;;   (no-match)      예산 안에서 증명 없음
;;;   (exhausted)     예산 소진 — 실패와 구분한다
;;;   (invalid why)   계층화 위반 등 계약 위반

;;; ---- 절 표면: (clause HEAD <- BODY...) -> (rule HEAD (BODY...)) ----
(define-form clause (head . rest)
  (let ((bodies (if (and (pair? rest) (equal (car rest) '<-)) (cdr rest) rest)))
    `(list (string->symbol "rule") ,head (,(string->symbol "list") ,@bodies))))

;;; ---- 조회 계약 ----
(define-function deduce-query (facts rules goal budget)
  (if (not (bd-atom? goal)) (list 'rejected 'goal)
  (let ((r (p-prove facts rules goal budget)))
    (if (equal (l-nth r 1) 'proof)
        (list 'ok (l-nth r 2))
        (if *exhausted*
            (list 'exhausted)
            (list 'no-match))))))

;;; 증명서까지 요구하는 형태: 찾은 증명을 p-proof-check 로 재검
(define-function deduce-proved (facts rules goal budget)
  (let ((q (deduce-query facts rules goal budget)))
    (if (not (equal (car q) 'ok))
        q
        (if (p-proof-check facts rules goal (car (cdr q)))
            (list 'ok 'certified)
            (list 'invalid 'uncertified)))))

;;; ---- 계층화 부정 계약: n-close 의 status 를 그대로 문제로 승격 ----
(define-function deduce-closed (facts rules goal budget)
  (let ((c (n-close facts rules budget)))
    (if (equal (l-nth c 0) 'unstratified)
        (list 'invalid 'unstratified)
        (if (equal (l-nth c 0) 'unknown)
            (list 'exhausted)
            (if (l-lookup goal (l-nth c 1))
                (list 'ok 'closed)
                (list 'no-match))))))

;;; ---- 0512: 결과 합 타입 + 전개 시점 완전성 ----
(defdata DEDUCE-RESULT (ok 1) (no-match 0) (exhausted 0) (invalid 1))
(define-function deduce-status (q)
  (match-data DEDUCE-RESULT q
    ((ok p) "ok")
    ((no-match) "no-match")
    ((exhausted) "exhausted")
    ((invalid w) "invalid")))
