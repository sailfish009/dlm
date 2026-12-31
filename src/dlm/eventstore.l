;;; dlm v0.0885 — native Maru event-sourced atomstore:
;;; canonical event encoding, SHA-256 hash chain, append/verify/replay,
;;; file save/load, tamper detection, and sync into DLM atoms/deliberation.
(define es-genesis "0000000000000000000000000000000000000000000000000000000000000000")
(define *es-events* ())

(define-function es-hex-digit (d)
  (if (< d 10) (vl-char->string (+ 48 d)) (vl-char->string (+ 87 d))))

(define-function es-sha256-hex (s)
  (let* ((n (string-length s)) (b (memory-block 4096)) (i 0) (out "") (j 0))
    (string-do c s
      (set-memory-block/at b i c)
      (set i (+ i 1)))
    (while (< j 32)
      (let* ((v (mb-bsha-byte b n j)) (hi (/ v 16)) (lo (- v (* hi 16))))
        (set out (concat-strings out (es-hex-digit hi) (es-hex-digit lo))))
      (set j (+ j 1)))
    out))

(define-function es-ev-seq (e) (vl-nth e 0))
(define-function es-ev-op (e) (vl-nth e 1))
(define-function es-ev-atom (e) (vl-nth e 2))
(define-function es-ev-key (e) (vl-nth e 3))
(define-function es-ev-value (e) (vl-nth e 4))
(define-function es-ev-prov (e) (vl-nth e 5))
(define-function es-ev-cert (e) (vl-nth e 6))
(define-function es-ev-prev (e) (vl-nth e 7))
(define-function es-ev-hash (e) (vl-nth e 8))

(define-function es-cert (atom key value)
  (es-sha256-hex (concat-strings atom "|" key "|" value)))

(define-function es-body (seq op atom key value prov cert)
  (concat-strings (number->string seq) "|" op "|" atom "|" key "|" value "|" prov "|" cert))

(define-function es-event-line (e)
  (concat-strings (es-body (es-ev-seq e) (es-ev-op e) (es-ev-atom e) (es-ev-key e)
                           (es-ev-value e) (es-ev-prov e) (es-ev-cert e))
                  "|" (es-ev-prev e) "|" (es-ev-hash e)))

(define-function es-remove-key (k xs)
  (if (not (pair? xs)) ()
    (if (equal k (car xs)) (cdr xs)
      (cons (car xs) (es-remove-key k (cdr xs))))))

(define-function es-add-key (k xs)
  (if (u-in? k xs) xs (vl-append xs (list k))))

(define-function es-append-event (op key value)
  (let* ((len (list-length *es-events*))
         (seq (+ len 1))
         (atom (concat-strings "fact:" key))
         (prov "native-maru-0885")
         (cert (es-cert atom key value))
         (last (if (> len 0) (vl-nth *es-events* (- len 1)) ()))
         (prev (if (> len 0) (es-ev-hash last) es-genesis))
         (body (es-body seq op atom key value prov cert))
         (h (es-sha256-hex (concat-strings prev body)))
         (ev (list seq op atom key value prov cert prev h)))
    (set *es-events* (vl-append *es-events* (list ev)))
    (list 'esappend (concat-strings (number->string seq) "|" h))))

(define-function es-verify-msg ()
  (let* ((prev es-genesis) (i 0) (err "") (last ""))
    (each e *es-events*
      (set i (+ i 1))
      (when (equal err "")
        (let* ((body (es-body (es-ev-seq e) (es-ev-op e) (es-ev-atom e) (es-ev-key e)
                              (es-ev-value e) (es-ev-prov e) (es-ev-cert e)))
               (h (es-sha256-hex (concat-strings prev body))))
          (cond
            ((not (equal (es-ev-seq e) i))
             (set err (concat-strings "seq_at_" (number->string i))))
            ((not (equal (es-ev-prev e) prev))
             (set err (concat-strings "prev_hash_at_" (number->string i))))
            ((not (equal (es-ev-hash e) h))
             (set err (concat-strings "event_hash_at_" (number->string i))))
            (else (set last h))))
        (set prev (es-ev-hash e))))
    (list err last)))

(define-function es-replay-state ()
  (let* ((active ()) (retracted ()))
    (each e *es-events*
      (let* ((op (es-ev-op e)) (key (es-ev-key e)))
        (cond
          ((equal op "promote")
           (set active (es-add-key key active))
           (set retracted (es-remove-key key retracted)))
          ((equal op "retract")
           (set active (es-remove-key key active))
           (set retracted (es-add-key key retracted))))))
    (list active retracted)))

(define-function es-events-text (xs)
  (if (not (pair? xs)) ""
    (concat-strings (es-event-line (car xs)) "\n" (es-events-text (cdr xs)))))

(define-function es-parse-event (line)
  (let* ((p (u-split-char line 124)))
    (if (< (list-length p) 9) ()
      (list (u-nat? (vl-nth p 0)) (vl-nth p 1) (vl-nth p 2) (vl-nth p 3)
            (vl-nth p 4) (vl-nth p 5) (vl-nth p 6) (vl-nth p 7) (vl-nth p 8)))))

(define-function es-tamper-event (e)
  (list (es-ev-seq e) (es-ev-op e) (es-ev-atom e) (es-ev-key e) "TAMPERED"
        (es-ev-prov e) (es-ev-cert e) (es-ev-prev e) (es-ev-hash e)))

(define-function es-tamper-list (xs target i)
  (if (not (pair? xs)) ()
    (if (= i target)
        (cons (es-tamper-event (car xs)) (es-tamper-list (cdr xs) target (+ i 1)))
      (cons (car xs) (es-tamper-list (cdr xs) target (+ i 1))))))


(define-function es-pair-remove (k xs)
  (if (not (pair? xs)) ()
    (if (equal k (car (car xs))) (cdr xs)
      (cons (car xs) (es-pair-remove k (cdr xs))))))

(define-function es-pair-put (k v xs)
  (let* ((rest (es-pair-remove k xs)))
    (vl-append rest (list (list k v)))))

(define-function es-replay-pairs ()
  (let* ((pairs ()))
    (each e *es-events*
      (let* ((op (es-ev-op e)) (k (es-ev-key e)) (v (es-ev-value e)))
        (cond
          ((equal op "promote") (set pairs (es-pair-put k v pairs)))
          ((equal op "retract") (set pairs (es-pair-remove k pairs))))))
    pairs))



(define-function es-write-file (path s)
  (let* ((fd (file-open path "w")) (n (string-length s)) (i 0))
    (while (< i n)
      (file-write-byte (string-at s i) fd)
      (set i (+ i 1)))
    (file-close fd)
    path))

(define-function es-lean-writes-text (xs)
  (if (not (pair? xs)) ""
    (let* ((e (car xs))
           (one (concat-strings "(" (number->string (es-ev-seq e)) ", 0, Array.replicate 1 MemByte.zero)"))
           (rest (es-lean-writes-text (cdr xs))))
      (if (equal rest "") one (concat-strings one ", " rest)))))

(define-function es-lean-source ()
  (let* ((base (vl-read-file "lean/MaruTraceBase0887.lean"))
         (writes (es-lean-writes-text *es-events*)))
    (concat-strings base
      "\ndef certCallerIds : List AllocId := [9001]\n"
      "def certWrites : List (AllocId × Nat × Array MemByte) := [" writes "]\n"
      "theorem cert_outside : ∀ w ∈ certWrites, w.1 ∉ certCallerIds := by decide\n"
      "def certProof := dlm_proof_store_writes_preserve_answers ({} : MemoryState) certWrites certCallerIds cert_outside\n"
      "#print axioms certProof\n"
      "#eval IO.println \"LEAN_CERT_OK\"\n")))
(defcmd ":eslean" (args)
  (let* ((src (es-lean-source)) (path "out/dlm_lean_cert_0887.lean")
         (logp "out/dlm_lean_check_0887.log")
         (out (begin (es-write-file path src)
                     (run-program "/research/toolchain/lean-4.28.0-linux/bin/lean" (list path) () () 'string ())))
         (txt (if (string? out) out "")))
    (es-write-file logp txt)
    (let* ((has_ok (u-contains? txt "LEAN_CERT_OK"))
           (has_ax (u-contains? txt "depends on axioms"))
           (bad (or (u-contains? txt "sorryAx") (u-contains? txt "Lean.ofReduceBool")
                    (u-contains? txt "trustCompiler") (u-contains? txt "error:"))))
      (list 'eslean (concat-strings (if (and has_ok has_ax (not bad)) "ok" "fail")
        "|events=" (number->string (list-length *es-events*))
        "|lean_ok=" (if has_ok "1" "0")
        "|axioms=" (if has_ax "1" "0")
        "|bad=" (if bad "1" "0"))))))

(defcmd ":esreset" (args) (begin (set *es-events* ()) (list 'esreset "ok")))
(defcmd ":esappend" (args)
  (let* ((op (car args)) (key (cadr args))
         (value (if (pair? (cdr (cdr args))) (car (cdr (cdr args))) key)))
    (es-append-event op key value)))
(defcmd ":esverify" (args)
  (let* ((r (es-verify-msg)) (err (car r)) (last (cadr r)))
    (if (equal err "")
        (list 'esverify (concat-strings "ok|" (number->string (list-length *es-events*)) "|" last))
      (list 'esverify (concat-strings "error|" err)))))
(defcmd ":esreplay" (args)
  (let* ((st (es-replay-state)) (a (car st)) (r (cadr st)))
    (list 'esreplay (concat-strings "active=" (number->string (list-length a))
                                    "|retracted=" (number->string (list-length r))))))
(defcmd ":esactive" (args)
  (let* ((a (car (es-replay-state))))
    (list 'esactive (concat-strings (number->string (list-length a)) "|"
      (if (pair? a) (u-join a ",") "none")))))
(defcmd ":esretracted" (args)
  (let* ((r (cadr (es-replay-state))))
    (list 'esretracted (concat-strings (number->string (list-length r)) "|"
      (if (pair? r) (u-join r ",") "none")))))
(defcmd ":esstatus" (args)
  (let* ((st (es-replay-state)) (a (car st)) (r (cadr st)) (n (list-length *es-events*))
         (last (if (> n 0) (es-ev-hash (vl-nth *es-events* (- n 1))) es-genesis)))
    (list 'esstatus (concat-strings "seq=" (number->string n)
      "|active=" (number->string (list-length a))
      "|retracted=" (number->string (list-length r))
      "|last=" last))))
(defcmd ":essave" (args)
  (let* ((path (car args)) (text (es-events-text *es-events*)))
    (vl-write-file path text)
    (list 'essave (concat-strings (number->string (list-length *es-events*)) "|" path))))
(defcmd ":esload" (args)
  (let* ((path (car args)) (text (vl-read-file path))
         (lines (keep (lambda (x) (> (string-length (u-trim x)) 0)) (u-lines text)))
         (evs (map es-parse-event lines)))
    (set *es-events* (keep (lambda (x) (pair? x)) evs))
    (list 'esload (number->string (list-length *es-events*)))))
(defcmd ":estamper" (args)
  (let* ((n (u-nat? (car args)))
         (idx (if (> n 0) (- n 1) 0)))
    (set *es-events* (es-tamper-list *es-events* idx 0))
    (list 'estamper (number->string n))))
(defcmd ":essync" (args)
  (let* ((st (es-replay-state)) (a (car st)) (r (cadr st)))
    (set *del-facts* a)
    (set *del-retracted* r)
    (list 'essync (concat-strings "active=" (number->string (list-length a))
                                  "|retracted=" (number->string (list-length r))))))
