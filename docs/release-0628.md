# dlm v0.0628 — symbolic repair for diagnostic-guided generation

Base: `dlm_v0.0627` (runtime `maru_v0.0027`). Prereg:
`00-prereg-0628.sh` (`00-prereg-0628.sha256`). Gate:
`G-DLM-DIAG-GUIDE-REPAIR`; suite `V0628-AGENT-ALL-PASS`.

## Change

Added `:mseguidx TARGET N PATH` in `src/dlm/maru_eval_learn.l`: generate forms
with learned canonical core-head arities (no arity perturbation), require the
root and every list node to have an observed diagnostic feature (no backoff),
and require every child prediction to be non-abstain/non-error and root
feature class distribution pure for TARGET. All repair/generation/prediction
remain inside DLM REPL; fresh Maru is only an independent verifier.

## Observed (100 forms per target; fresh-Maru labels)

- `list`:
  - standard v0627 `:mseguide`: true list **75/100**
  - repair `:mseguidx`: true list **91/100**
  - K=10 true-list fresh-Maru calls: random unguided **85** → repair **12**
- `bool`:
  - standard `:mseguide`: true bool **57/100**
  - repair `:mseguidx`: true bool **84/100**
  - K=10 true-bool fresh-Maru calls: random unguided **100** → repair **10**
- Fresh-Maru parse of all 200 repair-guided forms: **PASS**.
- No `:mseingest` retraining; saved state loaded unchanged.
- Gate: `G-DLM-DIAG-GUIDE-REPAIR PASS`; suite `V0628-AGENT-ALL-PASS`.

## Notes / limits

- Repair uses internal diagnostic/structure consistency; oracle feedback is
  not yet fed back into model counts in this version.
- Standard and repair sessions used the same saved model state and independent
  initial RNG seeds; unguided baseline was a 250-form `:msegen` batch.
- Residual non-target forms remain (e.g., list forms with `cdr` on improper
  cons yielding num/nil/bool; bool comparison false outcomes are class nil).
- Full historical `verify.sh` was not rerun; targeted gate only.
