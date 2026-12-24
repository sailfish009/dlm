# dlm v0.0655 — recursion + let/let* + fuel-safe in-REPL evaluator

Base: `dlm_v0.0654` in-REPL Maru evaluator subset; runtime
`maru_v0.0027`. Prereg: `00-prereg-0655.sh`
(`00-prereg-0655.sha256`). Gate: `G-DLM-EVAL-REC-LET`; suite
`V0655-AGENT-ALL-PASS`.

## What was built

Extended in-REPL evaluator:
- sequential body evaluation (`dual-eval-seq`);
- `let` (parallel bindings) and `let*` (sequential bindings) with proper
  scoping/env extension;
- recursive function calls through `pv-dual-fns` (e.g., `dual-fact`);
- default apply fuel lowered 500 → **160** so deep recursion returns
  `error|fuel` safely without hitting native Maru call-depth fatal.

Test files: `data/dual_rec.l` (`dual-fact`), `data/dual_let.l`
(`dual-let-add`), `data/dual_letseq.l` (`dual-letseq`).

## Observed

- Session A fresh REPL:
  - `dualapply dual-fact 0` → `1`
  - `dualapply dual-fact 5` → `120`
  - `dualapply dual-fact 10` → `3628800`
  - `dualapply dual-fact 500` → **`dual-fact|error|fuel`** (process rc0;
    no fatal recursion guard crash)
  - `dualapply dual-let-add 3 4` → `10`
  - `dualapply dual-letseq 3` → `9`
  - state saved with `pv-dual-saved-fns`.
- Session B fresh `:load state` only:
  - `dual-fact 5` → `120`; `dual-let-add 3 4` → `10`;
    `dual-letseq 3` → `9`; no codeload/learning commands.
- Session C fresh control: `dual-fact 5` → `error|unknown-fn`.
- Gate: `G-DLM-EVAL-REC-LET PASS`; suite `V0655-AGENT-ALL-PASS`.

## Limits

- Evaluator still supports a bounded Maru subset (no lambda, mutation,
  full error hierarchy, arbitrary special forms).
- Fuel 160 bounds total evaluation work and native stack depth; larger
  computations intentionally return `error|fuel`.
