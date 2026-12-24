# dlm v0.0640 — leave-target-out validation of feedback-state recovery

Base: `dlm_v0.0639` cost/leakage audit + `neurosym_v0.0069` fresh
candidates; runtime `maru_v0.0027`. Prereg: `00-prereg-0640.sh`
(`00-prereg-0640.sha256`). Gate: `G-DLM-DIAG-LTO`; suite
`V0640-AGENT-ALL-PASS`.

## Experiment

Reconstructed the exact source mapping of the 195 feedback forms from the
v0064 baseline (21 source functions / 11 target ids), verified exact
equality with saved feedback forms/classes, and rebuilt feedback states
from `recal_state` minus each target id's attributed feedback forms via
`:mseingest`. Re-evaluated all 68 functions with normalized ground forms,
constant-nil allowance, and arity risk gating on old/blind grids.

## Observed

- Feedback mapping exact: **195 forms**, **21 source functions**,
  **11 target ids** (`m0,m6,m8,m9,m13,m14,m18,m19,m21,m25,m26`).
- Baselines: old gated **36**, recal gated **47**, full feedback gated
  **64**; m32/m33 auto in all.
- LTO target survival:
  - target functions full auto: **22 / 22**;
  - target functions auto under own-target feedback removed: **15 / 22**
    (**68.2%** survival).
  - Losing auto under their own LTO: `m8` both folds, `m21` both folds,
    `m19` one fold, `m25` one fold, `m26` one fold.
  - Surviving LTO: `m0`, `m6`, `m9`, `m13`, `m14`, `m18` both folds
    plus one fold each of `m19`, `m25`, `m26`.
- Every LTO state has old/blind gate false **0** and retains m32/m33 auto.
- Gate: `G-DLM-DIAG-LTO PASS`; suite `V0640-AGENT-ALL-PASS`.

## Interpretation / limits

- Much of the recovery survives removal of target-specific feedback forms,
  because recal-state observations and exact-form lookup already cover
  many ground forms; feedback is locally necessary for m8/m21 and one
  fold of m19/m25/m26.
- This validates partial memorization/partial generalization and confirms
  m32/m33 zero-label transfer; per-target LTO results are empirical on
  these states.
- Full historical `verify.sh` was not rerun; targeted gate only.
