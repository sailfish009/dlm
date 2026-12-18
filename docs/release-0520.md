# Release 0.0520 — Bel forms: `uvar`, `dyn`, `defopt` (no VM change)

## What was taken from `/research/bel.lisp`
- `uvar` (bel.lisp:51) — one fresh-name facility. `src/maru/source/bel.l`: per-prefix counters in a
  single table (`uvar-of pfx`, `uvar-reset pfx`, `uvar` → "u1", "u2", ...).
- `dyn` (bel.lisp:365-380) — dynamic binding form: save old value → `set` → body → restore.
- `defopt` (bel.lisp's `(o var default)` parameter, `oktoparm`/`pass` 496-550) — optional arguments.
  Maru has dotted rest params (`(define-function f (a . r) ...)` works), so `defopt` expands into a
  `define-function` with a rest parameter and nested `let`s per optional.

## Gate `G-BEL` (agent 70 → 71)
    BEL-UVAR (zz1 zz2 ())            ; per-prefix counting; equal? on two fresh calls is ()
    BEL-DYN (2 1)                    ; body sees 2, restored to 1
    BEL-DYN-NEST (7 1)               ; nested dyn restores both levels
    BEL-OPT (15 7)                   ; (addo 5) uses default 10; (addo 5 2) overrides
    BEL-OPT2 ((1 1 2) (1 9 2) (1 9 8))  ; two optionals: 0, 1, 2 given
    BEL-RESET zz1                    ; uvar-reset then next is zz1
    BEL-ADT-DISTINCT ()              ; adt-fresh now delegates to uvar-of

## Unification of the five fresh-name helpers (partial, recorded)
- `adt-fresh` → `(uvar-of "adt-v")` — unified.
- `meta-fresh` kept: G-META asserts the literal names `(var g1)` in its outputs.
- `pc-fresh`/`pcf-fresh` kept: `boot.l:313` requires `source/patc.l` at boot; in the dev tree that
  require is served from the binary's embedded source snapshot (the new `source/bel.l` is not in it
  and the file path is not resolvable from the tree root), so patc must not depend on `bel.l`.
- `sig-fresh` kept: it is a per-term renaming map, not a fresh symbol stream.

## Boundaries hit while wiring (recorded)
- Partial hardcoded file lists inside `verify_agent.sh` (`G-SYM` loaded `boot logic adt spatial
  axioms`) failed once `adt.l` needed `uvar-of`; switched those two lines to `$FILES`.
- `tools/measure_match.py` has its own CH list; added `bel.l` (and adjusted its None-slot slice).
- `run.sh` oracle line hardcoded `boot logic adt`; added `bel.l`.
- Tried `(require "source/bel.l")` in `boot.l` (needed by the compiler-image build); dev runs then
  failed because `source/bel.l` is neither embedded nor under the cwd. Reverted; self-host fixed point
  passes (generation 1) with patc independent of bel.

## Verification
`bash verify_agent.sh` (71 gates, V0520-AGENT-ALL-PASS), `./verify.sh` (V0520-ALL-PASS),
`bash verify_tls.sh` (V0520-TLS-ALL-PASS), `bash verify_lang.sh`, `bash verify_secrets.sh`,
`bash tools/selfhost_fixedpoint.sh` (generation 1).
