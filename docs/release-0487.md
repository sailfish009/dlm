# dlm 0.0487 — the command boundary, restored

The 0104–0125 line had a rule: validate shape/type/arity at the command boundary, return
`(rejected107 CODE)`, and keep the process alive. The 04xx line did not carry that layer
across, and the same class of defect came back. Measured on 0.0486:

    (admit-rule 42)                   SIGSEGV (rc 139)
    (meta-lg 1 2)                     SIGSEGV
    (deduce-query () () 'x 100)       SIGSEGV
    (dlm 'holds)                      rc 18 (encode failure, session ends)
    (dlm 'observe 'notalist)          (ok facts 1)   ; garbage entered the knowledge base

The last one is worse than a crash: a non-pair observation becomes
`(fact f0 (atom parent (notalist ())))` and the session continues.

## Added (`src/dlm/boundary.l`)
    (bd-check op r) -> () | (rejected CODE)      CODE ∈ arity | type | observation | goal

Called as the first branch of the `dlm` dispatch; the empty-argument case is checked before
the dispatch is entered. Guards were added at three library entries that are callable
without going through `dlm`: `admit-rule` (rule shape), `meta-lg` (atom shape),
`deduce-query` (goal shape).

Principle: **normal results unchanged, malformed input only**. That is asserted by the
untouched `G-INGEST`/`G-SENT`/`G-ADMIT`/`G-DEDUCE`/`G-META` expectations, which all still
pass.

## Measured
    BD-OBS-BAD     (rejected observation)      BD-PAIRS      ()      ; state untouched
    BD-ADMIT-TYPE  (rejected type)             BD-LG-TYPE    (rejected type)
    BD-GOAL        (rejected goal)             BD-HOLDS-ARITY (rejected arity)
    BD-INGEST-ARITY (rejected arity)           BD-NOARGS     (rejected arity)
    BD-RETRACT-BAD (rejected observation)      BD-SAVE-TYPE  (rejected type)
    BD-ALIVE       true                        ; one process, ten malformed calls

## A defect the gate caught before release
The first version validated observation arguments with `bd-list?` only, which rejected the
**documented** call `(dlm 'observe "a" "b")` — entities are strings. `G-CERT` failed
immediately (`ADMIT (reject vacuous)`), because no facts existed to derive from. The
validator now accepts string or list per argument slot and rejects symbols. Recorded as D1
in `00-prereg-0487.sh`.

That is the value of keeping the existing gates on their original expected values: the new
validation could not quietly change what a valid call returns.

## Verified
    G-BOUNDARY PASS (11 assertions)
    V0487-ALL-PASS (44 agent gates)   V0487-TLS-ALL-PASS
    self-host fixed point             PASS (image1 == image0)

## Boundaries
- Validation is per-command and shallow: it checks that an argument is a list or a string,
  not that its contents are meaningful (an observation of `("a" "b")` is still accepted).
- The `rejected` tags are not registered anywhere else — a caller that pattern-matches on
  `(ok ...)`/`(abstain ...)` must be updated to handle a fourth shape.
- Three library entries gained guards; other exported functions (`deduce-proved`,
  `audit-strict`, `un`, `meta-run`) still trust their arguments.
