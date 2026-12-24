# dlm v0.0629 — oracle-feedback repair for diagnostic-guided generation

Base: `dlm_v0.0628` (runtime `maru_v0.0027`). Prereg:
`00-prereg-0629.sh` (`00-prereg-0629.sha256`). Gate:
`G-DLM-DIAG-ORACLE-FEEDBACK`; suite `V0629-AGENT-ALL-PASS`.

## Goal

Feed fresh-Maru oracle labels of phase1 mispredicted guided forms and all
their subforms back into the DLM diagnostic model via `:mseingest`, then
regenerate with `:mseguidx` and measure precision/oracle-call improvement.

## Observed

- Phase 1 (`:mseguidx` 100 each from base saved model):
  - list: true list **91/100**, K=10 oracle calls **12**
  - bool: true bool **84/100**, K=10 oracle calls **10**
- Oracle feedback:
  - mispredicted root forms: **25**
  - unique subforms fresh-labelled: **75** (nil 25, num 26, bool 14, list 9,
    num-zero 1)
  - `:mseingest` feedback rows 75: observed 411→**468**, features 210→**211**
- Phase 2 after feedback:
  - list: true list **100/100**, K=10 oracle calls **10**
  - bool: true bool **90/100**, K=10 oracle calls **10**
- Random unguided baseline: K=10 calls list **85**, bool **100**.
- Fresh-Maru parse of all phase2 200 guided forms: **PASS**.
- Feedback state `:save`/`:load`: status parity (observed 468, features 211,
  heads 18, leaves 17) and generation files created.
- Gate: `G-DLM-DIAG-ORACLE-FEEDBACK PASS`; suite
  `V0629-AGENT-ALL-PASS`.

## Notes / limits

- Feedback update is driven by fresh-Maru labels of mispredicted roots plus
  their subforms; all feature recounting/prediction/generation happens in DLM
  REPL via `:mseingest` and `:mseguidx`.
- Residual `bool` non-target forms remain (9 nil + 1 num) because comparison
  false outcomes are class nil and model feature mixture still permits one
  non-bool feature.
- Full historical `verify.sh` was not rerun; targeted gate only.
