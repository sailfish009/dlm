# dlm v0.0623 — compositional Maru evaluation-outcome learning in the DLM REPL

Base: `dlm_v0.0622` (default runtime `maru_v0.0027`). Prereg:
`00-prereg-0623.sh` (`00-prereg-0623.sha256`). Gate:
`G-MARU-EVAL-LEARN`; suite `V0623-AGENT-ALL-PASS`.

## Goal

Learn Maru evaluation semantics beyond syntax: outcome classes
`num / bool / nil / list / err` from fresh-Maru oracle labels, with all model
counting, feature learning, prediction, retraction and persistence inside the
DLM REPL (`src/dlm/maru_eval_learn.l`). Features are compositional:
`(head, child outcome classes) -> outcome class`, with head-only, leaf and
global backoff.

## Protocol / observed

- Structure model (`v0.0622`) ingests train corpus; DLM generates 160 train
  probe forms and 120 heldout probe forms from learned core-head arities and
  atom literals.
- Python driver collects unique train subforms and evaluates each in a fresh
  Maru process (`print` + `onerr`; crashes/timeouts classified `err`), then
  feeds form/class pairs back to DLM via `:mseingest`.
- Train: 343 unique observed forms; 120 feature patterns, 18 heads, 17 leaf
  forms.
- Heldout: 113 unique forms disjoint from train observed subforms; class
  counts: bool 18, num 28, err 23, nil 32, list 12.
- Outcome-class prediction:
  - DLM compositional model: **89/113 = 78.8%**
  - independent root-head-majority baseline: **71/113 = 62.8%**
  - independent global-majority baseline: **32/113 = 28.3%**
- Persistence: `:save`/`:load` reproduces all heldout predictions and status.
- Retraction: `:mseretract true` changes observed 343→342, features 120→109,
  leaves 17→16; persists through save/load.
- Reset: observed 0, generation abstains `no-model`.
- Gate: `G-MARU-EVAL-LEARN PASS`; suite `V0623-AGENT-ALL-PASS`.

## Notes / limits

- Probe grammar uses a bounded set of Maru core heads with arities learned
  from the v0.0622 structure model and literal atoms learned from the corpus.
- The fresh Maru oracle runs one form per process so runtime crashes (e.g.,
  hardware division-by-zero) are safely labelled `err`; labels come from the
  oracle, while learning/prediction remain inside DLM.
- Full historical `verify.sh` was not rerun; targeted gate only.
