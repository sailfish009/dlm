# dlm v0.0635 — ground-form list-literal rendering normalization

Base: `neurosym_v0.0063` fresh selected 64 functions + old/recalibrated DLM
diagnostic states + arity risk registry; runtime `maru_v0.0027`. Prereg:
`00-prereg-0635.sh` (`00-prereg-0635.sha256`). Gate:
`G-DLM-DIAG-RENDER-NORM`; suite `V0635-AGENT-ALL-PASS`.

## Change / experiment

Normalized diagnostic ground-form rendering. Earlier auto-accept pipelines
substituted evaluated Python input values into candidate bodies, causing
list data to render as `(1 2)` rather than source form `(list 1 2)`.
This version substitutes parsed source-AST input arguments and renders
source forms consistent with the diagnostic model's training distribution.
No retraining or state changes.

## Observed

- Ground-form output class consistency with independent evaluation:
  **350 / 350**.
- Old-state auto under normalized forms: **30** functions, false **0**
  on old and blind grids (previous raw-value rendering: 20).
- Recalibrated auto: **39** functions, false on old/blind grids
  **2** (`A:m16`, `B:m16`, key `('=', 2)`).
- Arity risk registry `{('=', 2)}`; gated auto: **37** functions,
  false **0** on old and blind grids.
- Recovered functions relative to v0634 gate (27): **10** functions —
  both folds of `m3`, `m24`, `m27`, `m28`, `m31`.
- Fresh verify calls: **54 / 128** (v0063 **74/128**).
- Integrated total calls: **61 / 139** (v0063 **81/139**).
- No `:mseingest`/`:mslingest`; gate `G-DLM-DIAG-RENDER-NORM PASS`;
  suite `V0635-AGENT-ALL-PASS`.

## Notes / limits

- The recovery is from correcting diagnostic input representation, not
  from additional learning; old-state auto also rises 20 -> 30 under the
  same normalization.
- Validation uses existing `neurosym_v0.0063` fresh candidates; full fresh
  re-synthesis integration remains the next step.
- Full historical `verify.sh` was not rerun; targeted gate only.
