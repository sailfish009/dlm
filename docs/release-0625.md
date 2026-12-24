# dlm v0.0625 — DLM diagnostic prefilter for neurosym candidate evaluation

Base: `dlm_v0.0624` + neurosym candidate pools from `neurosym_v0.0043`
(v0039 candidate definitions and v0043 active-synthesis selected functions).
Runtime: `maru_v0.0027`. Prereg: `00-prereg-0625.sh`
(`00-prereg-0625.sha256`). Gate: `G-DLM-DIAG-PREFILTER`; suite
`V0625-AGENT-ALL-PASS`.

## Goal

Use the DLM v0.0624 diagnostic outcome model as a pre-oracle filter for
neurosym candidate evaluation: load the saved DLM state (no retraining on
neurosym labels), predict diagnostic classes for ground Maru forms derived
from neurosym candidate function bodies and concrete literals, and compare
against fresh-Maru oracle labels.

## Observed

- Candidate pool: **227** unique ground forms
  - v0039 candidates: 77
  - v0043 active-synthesis selected functions: 150
- True classes: list 22, bool 28, nil 75, num 57, num-zero 25, err-fpe 4,
  err-segv 16.
- DLM diagnostic accuracy: **145/227 = 63.9%**
  - independent root-head-majority baseline: **121/227 = 53.3%**
- Error prefilter:
  - predicted error forms: **20**; true error forms: **20**
  - TP 16 / FP 4 / FN 4 / TN 203
  - valid retention: **203/207 = 98.1%**
  - error recall: **16/20 = 80.0%**, error precision 16/20 = 80.0%
  - screening by predicted-error skips 207/227 fresh-Maru calls (91.2%)
- Valid-candidate batch collection (K=100):
  - original order oracle calls: **107**
  - predicted-valid-first order oracle calls: **103** (−3.7%)
- DLM state loaded intact (`observed >0`, no `:mseingest`/`:mslingest` used in
  the prefilter session).
- Gate: `G-DLM-DIAG-PREFILTER PASS`; suite `V0625-AGENT-ALL-PASS`.

## Notes / limits

- Prefilter accuracy is moderate; 4 valid forms were predicted as errors and
  4 true errors were predicted valid. Valid retention is high, and screening
  trades error recall for skipped oracle calls.
- Neurosym ground forms can share simple core subforms with the v0.0624
  training observations; the DLM diagnostic state was not retrained on
  neurosym labels.
- Fresh Maru evaluation is per-form process; crash signals are classified as
  diagnostic error classes.
- Full historical `verify.sh` was not rerun; targeted gate only.
