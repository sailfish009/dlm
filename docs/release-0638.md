# dlm v0.0638 — constant-nil candidate admission relaxation

Base: `dlm_v0.0637` exact-form diagnostic predictor + `neurosym_v0.0068`
full fresh 34-target / 68-function selected candidates; runtime
`maru_v0.0027`. Prereg: `00-prereg-0638.sh`
(`00-prereg-0638.sha256`). Gate: `G-DLM-DIAG-CONST-NIL`; suite
`V0638-AGENT-ALL-PASS`.

## Change / experiment

Relaxed the all-nil expected exclusion only for candidates whose body is
the literal empty list `()` (constant nil, returning nil for every input
by construction). All other compatibility and arity risk-gating conditions
were unchanged; no retraining/ingestion. Evaluated all 68 functions with
old/blind grid audits.

## Observed

- Baseline gate: **62 / 68** auto, false old/blind **0**.
- Relaxed constant-nil gate: **64 / 68** auto, false old/blind **0**.
- Recovered: **A:m11, B:m11** (constant-nil candidates).
- Remaining non-auto 4: `A:m1`, `B:m1`, `A:m16`, `B:m16` (equality-risk).
- Risk registry remains `{('=', 2)}`.
- Fresh verify calls: **12/136 -> 8/136**.
- Integrated total calls: **19/147 -> 15/147**.
- Ground-form output class consistency: **370 / 370**.
- No `:mseingest`; gate `G-DLM-DIAG-CONST-NIL PASS`; suite
  `V0638-AGENT-ALL-PASS`.

## Notes / limits

- Exploratory search for another hand-written unseen template feasible
  within the current size-8 grammar bound found no eligible new target;
  the size-9 real target `tp-idx` timed out under bound 9, so this
  calibration recovery was chosen instead.
- The relaxation is syntax-guarded (literal `()` body) and empirically
  grid-audited; it remains a benchmark-calibrated policy.
- Full historical `verify.sh` was not rerun; targeted gate only.
