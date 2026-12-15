# Release 0.0512 — `defdata` + `match-data`: sum types with expansion-time exhaustiveness

## Build (`src/maru/source/adt.l`, ~60 lines)
- `(defdata NAME (ctor arity) ...)` registers a sum type; values keep the existing tagged-list form
  `(ctor arg1 ...)` / `(ctor)`.
- `(match-data TYPE EXPR pat -> body ...)` expands at load time into a `let` + nested `if` chain
  that destructures constructor arguments; a `_` pattern acts as a catch-all.
- **Exhaustiveness check at expansion time**: if no `_` clause and a declared constructor is
  missing, expansion calls `error` (`match-data: non-exhaustive TYPE missing CTOR`) and loading
  fails (rc 18). Unknown types also fail (`match-data: unknown type ...`).
- Implemented on `define-form` only — no VM/LLVM change, self-host fixed point untouched.

## Applied
- `src/dlm/deduce.l`: `(defdata DEDUCE-RESULT (ok 1) (no-match 0) (exhausted 0) (invalid 1))`
  and `deduce-status` with a complete 4-way `match-data`.
- `src/agent/agent.l`: `(defdata STALE (none 0) (supported 0) (fact 0) (rule 0))`, `stale-tag`
  (wraps `()` as `(none)`), `stale-label` matching the 4 verdicts.

## Gate (`G-ADT`)
- `ADT-COLOR (R G B)` — user-defined type + argument binding.
- `ADT-DEDUCE (ok no-match exhausted invalid)` — all 4 constructors.
- `ADT-REAL-DEDUCE ok` — a live `deduce-query` result through `match-data`.
- `ADT-STALE (ok rederivable missing-fact missing-rule)`.
- Negative controls (files that must fail to load):
  - `test_adt_missing.l` (DEDUCE-RESULT without `exhausted`) → exit 18,
    `match-data: non-exhaustive DEDUCE-RESULT missing exhausted`, body never runs.
  - `test_adt_missing2.l` (STALE without `supported`) → exit 18,
    `match-data: non-exhaustive STALE missing supported`.

## Deviation / faults during the release (recorded)
- `stale-tag` first returned a bare symbol; `match-data` reads `(car v)` so the value must be a list
  — wrapped as `(list ...)` (value contract: tagged list).
- Channel lists live in `verify*.sh`, `repl.sh`, `run.sh` and five `tools/*.py`; adding `adt.l` by a
  blind string replace produced a single Python list element containing a space (`"logic.l adt.l"`)
  which broke `bench_synergy.py`, and it corrupted an ARMS tuple in `measure_match.py`. Both fixed;
  `measure_match.py` does not need `adt.l` (it never loads `agent.l`).

## Verification
Agent 65 → 66 (`G-ADT`). `V0512-ALL-PASS`, `V0512-TLS-ALL-PASS`, `V0512-LANG-ALL-PASS`,
`V0512-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
`bash verify_all.sh` — 실측 7m48s, exit 0, `V0512-ALL-SUITES-PASS`.
