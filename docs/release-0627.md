# dlm v0.0627 — diagnostic-guided Maru form generation

Base: `dlm_v0.0626` (runtime `maru_v0.0027`). Prereg:
`00-prereg-0627.sh` (`00-prereg-0627.sha256`). Gate:
`G-DLM-DIAG-GUIDE-GEN`; suite `V0627-AGENT-ALL-PASS`.

## Change

Added `:mseguide TARGET N PATH` inside the DLM diagnostic module: sample forms
from the learned v0622 structural grammar, predict diagnostic class with the
loaded v0624/0626 model, and write only forms predicted as `TARGET`. All
generation, prediction and filtering happen in the DLM REPL; fresh-Maru oracle
calls are used only for independent verification/scoring.

## Observed

- DLM session loaded saved diagnostic state (no `:mseingest` retraining),
  ingested v0622 train structure, generated 250 unguided baseline forms and
  30 guided forms each for targets `list` and `bool`.
- Fresh-Maru parse of all 60 guided forms: **PASS**.
- Guided form true-class composition:
  - `list` target: 30 forms → true list **23**, err-soft 3, err-segv 4
  - `bool` target: 30 forms → true bool **18**, nil 8, err-soft 3, err-segv 1
- Fresh-Maru oracle calls needed to collect K=10 true target-class forms:
  - `list`: unguided random-order **85** calls → guided **12** calls
  - `bool`: unguided random-order **100** calls → guided **17** calls
- Gate: `G-DLM-DIAG-GUIDE-GEN PASS`; suite `V0627-AGENT-ALL-PASS`.

## Notes / limits

- Guided generation remains imperfect: predicted error forms still appear
  occasionally, and `bool`/`list` true precision is below 100%.
- Unguided baseline is a single deterministic 250-form batch; K=10 is fixed
  and the class mix is reported for reproducibility.
- Full historical `verify.sh` was not rerun; targeted gate only.
