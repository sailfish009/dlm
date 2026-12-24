# dlm v0.0633 — blind grid validation of risk-gated auto-accept

Base: `dlm_v0.0632` risk-gated auto-accept + `dlm_v0.0631` recalibrated
diagnostic state; `neurosym_v0.0061` 32-target selected candidates; runtime
`maru_v0.0027`. Prereg: `00-prereg-0633.sh` (`00-prereg-0633.sha256`).
Gate: `G-DLM-DIAG-RISKGATE-BLIND`; suite `V0633-AGENT-ALL-PASS`.

## Change / experiment

Blind error-grid generalization test with no retraining. Risk heads were
derived only from false-grid auto-accepts on the original v0632 audit grid.
The derived risk-gated policy was then evaluated on a new disjoint
deterministic grid with fresh numeric inputs, list values, and
type-mismatch rows. Old-state auto, recalibrated auto, and risk-gated auto
were compared on the blind grid.

## Observed

- Heldout diagnostic accuracy: old **65/145**, recalibrated **87/145**.
- Auto counts: old **22**, recalibrated **29**, risk-gated **26**;
  risk head set derived from original grid: `{=}`.
- Closed original grid: recalibrated false **2** (both `=`).
- Blind grid:
  - old-state auto false: **0**
  - recalibrated auto false: **2**, both root head `=` (`A:m16`, `B:m1`)
  - risk-gated auto false: **0**
- Blind false heads `{=}` are a subset of the risk heads derived from the
  original grid.
- Heldout fresh calls: **102 -> 90** (saved **70/160** vs old **58/160**).
- No `:mseingest`; gate `G-DLM-DIAG-RISKGATE-BLIND PASS`; suite
  `V0633-AGENT-ALL-PASS`.

## Notes / limits

- The blind grid is deterministic and constructed by the experimenter; it
  tests transfer across inputs of the same kind/error categories, not
  arbitrary semantic inputs.
- Zero false accepts on both grids remains empirical evidence for the risk
  policy; it does not prove universal semantic safety for a class-only
  diagnostic model.
- Full historical `verify.sh` was not rerun; targeted gate only.
