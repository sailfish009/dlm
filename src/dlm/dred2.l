;;; dred2.l — 지지(justification) 기반 증분 유지: 삭제도 국소 비용 (0.0295).
;;;
;;; 항목: (key atom justs)
;;;   EDB  : justs = (edb)
;;;   파생 : justs = ((rid childkey ...) ...)
;;; 삭제 : 인용 지지 제거 → 지지 없으면 항목 삭제(전파). 지지가 남으면 유지(다이아몬드).
;;; 규칙삭제: 그 rid 지지 제거 후 동일 전파.
;;; 계측 : *d2-work* = 도출 시도 + 지지 검사 수.
;;;
;;; 선행 조건: logic, infer, infer_idx(dr-rest-body 재사용).

(define *d2-entries* ())
(define *d2-rules* ())
(define *d2-edb* ())
(define *d2-work* 0)
(define *d2-fcache* ())

(define-function d2-key (a) (l-atom-key a))
(define-function d2-atoms ()
  (let ((out ()) (cur *d2-entries*))
    (while (pair? cur)
      (set out (cons (car (cdr (car cur))) out))
      (set cur (cdr cur)))
    out))
(define-function d2-facts () *d2-fcache*)
(define-function d2-rebuild-cache ()
  (let ((out ()) (cur *d2-entries*))
    (while (pair? cur) (set out (cons (l-fact "d" (car (cdr (car cur)))) out)) (set cur (cdr cur)))
    (set *d2-fcache* out)))

;; ---------- 항목 접근 ----------
(define-function d2-entry (key entries)
  (let ((cur entries) (out ()))
    (while (and (pair? cur) (not (pair? out)))
      (set *d2-work* (+ *d2-work* 1))
      (if (equal key (car (car cur))) (set out (car cur)))
      (set cur (cdr cur)))
    out))

(define-function d2-has? (atom) (pair? (d2-entry (d2-key atom) *d2-entries*)))

(define-function d2-put (entries key atom justs)
  (let ((out ()) (cur entries) (done 0))
    (while (pair? cur)
      (if (and (= done 0) (equal key (car (car cur))))
        (begin (set out (cons (list key atom justs) out)) (set done 1))
        (set out (cons (car cur) out)))
      (set cur (cdr cur)))
    (if (= done 1) out (cons (list key atom justs) out))))

(define-function d2-add-just (key atom just)
  (let ((e (d2-entry key *d2-entries*)))
    (if (pair? e)
      (set *d2-entries* (d2-put *d2-entries* key (car (cdr e)) (cons just (car (cdr (cdr e))))))
      (begin
        (set *d2-entries* (d2-put *d2-entries* key atom (list just)))
        (set *d2-fcache* (cons (l-fact "d" atom) *d2-fcache*))))))

;; ---------- 도출(지지 포함) ----------
(define-function d2-child-keys (body sub acc)
  (if (not (pair? body)) acc
    (d2-child-keys (cdr body) sub (cons (d2-key (l-subst-atom (car body) sub)) acc))))

(define-function d2-heads (rid r subs i new)
  (if (>= i (l-len subs)) new
    (let* ((sub (l-nth subs i)) (h (l-subst-atom (l-head r) sub)))
      (if (not (l-ground-atom? h)) (d2-heads rid r subs (+ i 1) new)
        (let* ((key (d2-key h)) (kids (d2-child-keys (l-body r) sub ()))
               (was (d2-has? h)))
          (set *d2-work* (+ *d2-work* 1))
          (d2-add-just key h (cons rid kids))
          (if was (d2-heads rid r subs (+ i 1) new)
            (d2-heads rid r subs (+ i 1) (cons h new))))))))

(define-function d2-solve (body sub)
  (set *steps* 0) (set *exhausted* false) (set *budget* 4000000)
  (let ((r (l-solve body (d2-facts) sub)))
    (set *d2-work* (+ *d2-work* *steps*)) r))

(define-function d2-atom-loop (rid r frontier new pos i)
  (if (>= i (l-len frontier)) new
    (let* ((d (l-nth frontier i))
           (s0 (l-unify-atom (l-nth (l-body r) pos) d (l-subst ()))))
      (if (not s0) (d2-atom-loop rid r frontier new pos (+ i 1))
        (let* ((rest (dr-rest-body (l-body r) pos 0 ()))
               (subs (d2-solve rest s0))
               (nn (d2-heads rid r subs 0 new)))
          (d2-atom-loop rid r frontier nn pos (+ i 1)))))))

(define-function d2-pos-loop (rid r frontier new pos)
  (if (>= pos (l-len (l-body r))) new
    (let ((nn (d2-atom-loop rid r frontier new pos 0)))
      (d2-pos-loop rid r frontier nn (+ pos 1)))))

(define-function d2-apply-rule (rid r frontier new)
  (if (not (pair? frontier)) new
    (d2-pos-loop rid r frontier new 0)))

;; ---------- 포화 ----------
(define-function d2-saturate (frontier)
  (if (not (pair? frontier)) 0
    (let ((new ()) (cur *d2-rules*))
      (while (pair? cur)
        (set new (d2-apply-rule (dr-rid (car cur)) (dr-rule (car cur)) frontier new))
        (set cur (cdr cur)))
      (d2-saturate new))))

(define-function d2-full (edb rules)
  (set *d2-edb* edb) (set *d2-rules* rules) (set *d2-entries* ()) (set *d2-work* 0)
  (let ((cur edb))
    (while (pair? cur)
      (d2-add-just (d2-key (car cur)) (car cur) 'edb)
      (set cur (cdr cur))))
  (d2-rebuild-cache)
  (d2-saturate edb) 0)

;; ---------- 삭제/추가 ----------
(define-function d2-any-dead (kids dead)
  (let ((cur kids) (hit false))
    (while (and (pair? cur) (not hit))
      (if (l-member? (car cur) dead) (set hit true)) (set cur (cdr cur)))
    hit))

(define-function d2-filter-dead (justs dead acc)
  (if (not (pair? justs)) acc
    (let ((j (car justs)))
      (set *d2-work* (+ *d2-work* 1))
      (if (and (pair? (cdr j)) (d2-any-dead (cdr j) dead))
        (d2-filter-dead (cdr justs) dead acc)
        (d2-filter-dead (cdr justs) dead (cons j acc))))))

(define-function d2-filter-rid (justs rid acc)
  (if (not (pair? justs)) acc
    (let ((j (car justs)))
      (set *d2-work* (+ *d2-work* 1))
      (if (equal rid (car j))
        (d2-filter-rid (cdr justs) rid acc)
        (d2-filter-rid (cdr justs) rid (cons j acc))))))

(define-function d2-filter-edb (justs acc)
  (if (not (pair? justs)) acc
    (if (equal 'edb (car justs)) (d2-filter-edb (cdr justs) acc)
      (d2-filter-edb (cdr justs) (cons (car justs) acc)))))

(define-function d2-cascade (dead)
  (let ((changed true))
    (while changed
      (set changed false)
      (let ((cur *d2-entries*) (keep ()))
        (while (pair? cur)
          (let* ((e (car cur)) (key (car e)) (atom (car (cdr e))) (justs (car (cdr (cdr e)))))
            (if (l-member? key dead)
              (set changed true)
              (let ((j2 (d2-filter-dead justs dead ())))
                (if (and (not (pair? j2)) (not (l-member? 'edb justs)))
                  (begin (set changed true) (set dead (cons key dead)))
                  (set keep (cons (list key atom j2) keep))))))
          (set cur (cdr cur)))
        (set *d2-entries* keep)))
    dead))

(define-function d2-del-edb (atom)
  (set *d2-edb* (l-filter (lambda (a) (not (equal a atom))) *d2-edb*))
  (let ((key (d2-key atom)) (e (d2-entry (d2-key atom) *d2-entries*)))
    (if (not (pair? e)) 0
      (let ((j2 (d2-filter-edb (car (cdr (cdr e))) ())))
        (if (pair? j2)
          (d2-put *d2-entries* key atom j2)
          (begin
            (set *d2-entries* (d2-put *d2-entries* key atom j2))
            (d2-cascade (list key))
            (d2-rebuild-cache))))
      0)))

(define-function d2-del-rule (rid)
  (set *d2-rules* (l-filter (lambda (x) (not (equal rid (dr-rid x)))) *d2-rules*))
  (let ((cur *d2-entries*) (out ()) (dead ()))
    (while (pair? cur)
      (let* ((e (car cur)) (key (car e)) (atom (car (cdr e))) (justs (car (cdr (cdr e)))))
        (let ((j2 (d2-filter-rid justs rid ())))
          (if (and (not (pair? j2)) (not (l-member? 'edb justs)))
            (set dead (cons key dead))
            (set out (cons (list key atom j2) out)))))
      (set cur (cdr cur)))
    (set *d2-entries* out)
    (d2-cascade dead)
    (d2-rebuild-cache) 0))

(define-function d2-loop-rule (rid r frontier)
  (if (not (pair? frontier)) 0
    (let ((new (d2-apply-rule rid r frontier ())))
      (d2-loop-rule rid r new))))

(define-function d2-saturate-rule (rid r)
  (d2-loop-rule rid r (d2-atoms)))

(define-function d2-add-rule (rid r)
  (set *d2-rules* (l-append *d2-rules* (list (list rid r))))
  (d2-saturate-rule rid r) 0)

(define-function d2-add-edb (atom)
  (d2-add-just (d2-key atom) atom 'edb)
  (d2-saturate (list atom)) 0)


