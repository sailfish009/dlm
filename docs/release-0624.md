# dlm v0.0624 — finer evaluation diagnostics and arity-perturbed probes

Base: `dlm_v0.0623` (runtime `maru_v0.0027`). Prereg:
`00-prereg-0624.sh` (`00-prereg-0624.sha256`). Gate:
`G-MARU-DIAG-LEARN`; suite `V0624-AGENT-ALL-PASS`.

## Goal

Refine the v0.0623 outcome-class learner to finer diagnostics from fresh-Maru
oracle processes, including error causes (`err-soft`, `err-symbol`,
`err-segv`, `err-fpe`, `err-exit`) and zero-vs-nonzero numeric outputs, and
perturb learned core-head arities in about 20% of generated probe forms.
The DLM REPL still performs all feature counting, prediction, retraction and
persistence; Python drives REPL stdin, runs fresh-Maru oracle processes, and
scores independently.

## Observed

- Train: 180 generated forms, 411 unique observed subforms, 210 feature
  patterns, 18 heads, 17 leaf forms.
- Heldout: 124 unique forms disjoint from train observed subforms;
  classes: `err-segv` 15, `list` 14, `nil` 30, `num` 20, `err-soft` 11,
  `bool` 28, `num-zero` 5, `err-symbol` 1.
- Diagnostic prediction:
  - DLM compositional model: **81/124 = 65.3%**
  - root-head-majority baseline: **72/124 = 58.1%**
  - global-majority baseline: **30/124 = 24.2%**
- Malformed-arity heldout forms (root arity differs from train majority):
  **28/124**; DLM correct **15/28** vs head baseline **14/28**.
- Error-cause classes present in heldout: `err-segv`, `err-soft`,
  `err-symbol` (3 classes).
- Persistence: `:save`/`:load` reproduces predictions and status.
- Retraction: `:mseretract true` changes observed 411→410, features 210→187,
  leaves 17→16; persists through save/load.
- Reset: observed 0, generation abstains `no-model`.
- Gate: `G-MARU-DIAG-LEARN PASS`; suite `V0624-AGENT-ALL-PASS`.

## Notes / limits

- Fresh-Maru oracle runs one form per process; crash return codes and output
  are mapped to coarse diagnostic classes (process signal/symbol/sorft).
- The probe grammar uses bounded Maru core heads; arities come from the
  v0.0622 structure model, with deliberate ±1 perturbations for ~20% of forms.
- The malformed-arity subset remains small (28 forms), and some finer classes
  such as `err-fpe`/`err-exit` did not appear in this heldout split.
- Full historical `verify.sh` was not rerun; targeted gate only.
