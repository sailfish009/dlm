# dlm v0.0636 — oracle-feedback repair of normalized-form false rejects

Base: normalized ground-form diagnostic pipeline + `neurosym_v0.0064`
fresh selected 64 functions; old/recalibrated states; runtime
`maru_v0.0027`. Prereg: `00-prereg-0636.sh` (`00-prereg-0636.sha256`).
Gate: `G-DLM-DIAG-FEEDBACK-REPAIR`; suite `V0636-AGENT-ALL-PASS`.

## Change / experiment

Collected mispredicted root ground forms and all valid subforms from
grid-ok non-auto candidates (21 source functions), labeled them by the
independent evaluator, ingested **195** unique feedback forms/classes into
the recalibrated DLM diagnostic state via `:mseingest`, persisted/reloaded
the state, and re-evaluated auto-accept on all 64 functions with arity risk
gating and old/blind grid audits.

## Observed

- Baseline normalized gate: **37** auto (old 30, recal 39), 0 false
  old/blind.
- Feedback sources: **21** functions; feedback forms: **195**.
- Feedback state:
  - compatible auto: **51** functions, old-grid false **2**
    (`('=', 2)`);
  - arity-risk-gated auto: **49** functions, old-grid and blind-grid
    false **0**;
  - recovered **12** functions relative to baseline:
    both folds of `m0`, `m6`, `m8`, `m9`, `m13`, `m14`.
- Fresh verify calls: **54 / 128 -> 30 / 128**.
- Integrated total calls: **61 / 139 -> 37 / 139**.
- Save/load prediction parity: PASS.
- Gate: `G-DLM-DIAG-FEEDBACK-REPAIR PASS`; suite
  `V0636-AGENT-ALL-PASS`.

## Notes / limits

- Feedback labels come from independent evaluation of candidate subforms,
  not target expected labels; this is an offline diagnostic-state repair
  experiment using labeled candidate forms.
- Risk registry remains arity-scoped `{('=', 2)}`; zero false is empirical
  on old/blind grids, not universal semantic-safety proof.
- Full historical `verify.sh` was not rerun; targeted gate only.
