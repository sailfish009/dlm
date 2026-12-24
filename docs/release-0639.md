# dlm v0.0639 — oracle-cost and exact-lookup leakage audit

Base: `neurosym_v0.0069` full fresh 34-target / 68-function candidates +
old/recal/feedback DLM states + exact-form predictor; runtime
`maru_v0.0027`. Prereg: `00-prereg-0639.sh`
(`00-prereg-0639.sha256`). Gate: `G-DLM-DIAG-COST-LEAKAGE`; suite
`V0639-AGENT-ALL-PASS`.

## What was measured

Parsed persisted observation sets from the three states, computed exact-form
lookup hit rates on auto-accepted normalized ground forms, separated direct
feedback-form overlap, and compared old / recalibrated / feedback-no-exact /
feedback-exact variants on old and blind grids.

## Observed

- State observations: old **500** → recalibrated **859** (+359) →
  feedback **1029** (+170).
- Feedback forms: **195** submitted = **170 new keys** + **25 already
  known** in the recalibrated state.
- Final auto: **64/68** functions, **342/370** normalized ground-form row
  occurrences.
- Exact-form lookup:
  - **234/342** auto row occurrences hit (68.4%);
  - **164/266** unique auto forms hit (61.7%);
  - **23** auto functions all-hit, **50** any-hit, **14** no-hit;
  - **61/195** submitted feedback forms directly match auto ground forms.
- Variant comparison (all with arity risk gating where applicable):
  - old: compat 36, gated 36, fresh 64/136, integrated 71/147;
  - recalibrated: compat 50, gated 47, fresh 42/136, integrated 49/147;
  - feedback-no-exact: compat 57, gated 55, fresh 26/136, integrated 33/147;
  - feedback-exact: compat 67, gated 64, fresh 8/136, integrated 15/147.
- Cost accounting:
  - final run saves **342 row evaluations** and **128 fresh-process calls**
    (136 → 8);
  - loaded feedback state carries **1029 offline form labels**, so single-run
    net label balance is **-687 rows** and **-901 process calls**;
  - full-state break-even is **4 runs** at row level and **9 runs** at
    process-call level; marginal 195-form feedback charge breaks even in
    **1 run** (rows) or **2 runs** (process calls).
- Gate: `G-DLM-DIAG-COST-LEAKAGE PASS`; suite `V0639-AGENT-ALL-PASS`.

## Interpretation / limits

- Exact lookup contributes materially (no-exact gated 55 → exact 64), and
  many auto forms are stored observations; the final single-run accounting
  is negative when offline labels are charged. Savings claims must state
  whether labels are amortized over repeated runs or prior experiments.
- This is an audit of existing artifacts; no model/state/ingestion change.
- Full historical `verify.sh` was not rerun; targeted gate only.
