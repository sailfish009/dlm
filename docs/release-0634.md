# dlm v0.0634 — arity-scoped risk registry recovers safe equality candidates

Base: `dlm_v0.0633` blind-validated risk gating + `neurosym_v0.0062`
full-fresh selected candidates; runtime `maru_v0.0027`. Prereg:
`00-prereg-0634.sh` (`00-prereg-0634.sha256`). Gate:
`G-DLM-DIAG-ARITY-RISK`; suite `V0634-AGENT-ALL-PASS`.

## Change / experiment

Refined the risk registry scope from root head only to
`(root head, arity)`. Risk keys were derived solely from recalibrated
auto-accept false-grid keys on the original grid; no retraining. Evaluated
old-state auto, recalibrated auto, head-only gated auto, and arity-gated
auto on old grid and disjoint blind grid; measured recovered functions and
fresh-call savings against v0062.

## Observed

- Old auto: **20** functions (0 false old/blind).
- Recalibrated auto: **29** functions, false both grids
  `A:m16`, `B:m16`, both `(head='=', arity=2)`.
- Risk registry:
  - head-only: `{=}`
  - arity-scoped: `{('=', 2)}`
- Head-only gated auto: **25**, 0 false old/blind.
- Arity-gated auto: **27**, 0 false old/blind.
  - Recovered safe candidates: `A:m2`, `B:m2` (arity-1 `=`)
- Fresh verify calls: old **88 / 128**, head-gated **78 / 128**,
  arity-gated **74 / 128**.
- Integrated total calls: **81 / 139** (v0062: **85 / 139**).
- No `:mseingest`/`:mslingest`; gate `G-DLM-DIAG-ARITY-RISK PASS`;
  suite `V0634-AGENT-ALL-PASS`.

## Notes / limits

- The arity-scoped registry is derived from observed false-grid keys on the
  current 64 functions; arity-1 `=` candidates are safe on both grids here,
  which is empirical evidence within this benchmark suite.
- This version validates the refined registry on existing fresh candidates;
  full fresh re-synthesis integration remains the next step.
- Full historical `verify.sh` was not rerun; targeted gate only.
