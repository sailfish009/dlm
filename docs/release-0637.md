# dlm v0.0637 — exact-form memory lookup in diagnostic predictor

Base: `dlm_v0.0636` feedback state/pipeline + `neurosym_v0.0065` fresh
selected 64 functions; runtime `maru_v0.0027`. Prereg:
`00-prereg-0637.sh` (`00-prereg-0637.sha256`). Gate:
`G-DLM-DIAG-EXACT-MEMORY`; suite `V0637-AGENT-ALL-PASS`.

## Change / experiment

Added exact-form memory lookup to the DLM diagnostic predictor
(`src/dlm/maru_eval_learn.l`): before compositional
`(head, child-class)` prediction, render the form key and return the class
stored in `pv-mse-obs` when present. Loaded the persisted v0636 feedback
state (observed 1029) without new ingestion. Evaluated all 64 fresh
candidates on normalized ground forms with old/blind grid audits.

## Observed

- Ground-form output class consistency: **350 / 350**.
- Old state with new predictor: auto **30**.
- Feedback state with exact lookup: compatible auto **61** functions,
  old/blind grid false **3** (all blocked by arity risk registry
  `{('=', 2)}`).
- Arity-risk-gated auto: **58** functions, old/blind grid false **0**.
- Recovered 9 arithmetic zero-result candidates: both folds of `m18`,
  `m19`, `m21`, `m25` plus `A:m26`.
- Remaining non-auto 6: `A:m1`, `B:m1`, `A:m11`, `B:m11`, `A:m16`,
  `B:m16` (false-grid / all-nil classes).
- Fresh verify calls: **12 / 128** (v0065 30/128).
- Integrated total calls: **19 / 139** (v0065 37/139).
- Save/load prediction parity: PASS; no `:mseingest`.
- Gate: `G-DLM-DIAG-EXACT-MEMORY PASS`; suite `V0637-AGENT-ALL-PASS`.

## Notes / limits

- Exact-form lookup is memory-based; it rewards observed ground forms and
  does not by itself guarantee semantic generalization on unseen inputs.
  Zero false remains empirically audited on old/blind grids.
- Remaining 6 non-auto candidates include intentionally withheld all-nil
  and arity-2 equality-risk cases.
- Full historical `verify.sh` was not rerun; targeted gate only.
