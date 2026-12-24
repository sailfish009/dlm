# dlm v0.0641 — stress-grid safety audit and hidden false auto-accept

Base: `dlm_v0.0640` LTO audit + `neurosym_v0.0069` fresh candidates;
runtime `maru_v0.0027`. Prereg: `00-prereg-0641.sh`
(`00-prereg-0641.sha256`). Gate: `G-DLM-DIAG-STRESS-GRID`; suite
`V0641-AGENT-ALL-PASS`.

## Change / experiment

Added six new stress grids (grid3, grid4, random seeds 111/222/333/444)
covering numeric/list values and type-mismatch rows across all 68
functions; evaluated target/candidate parity and audited the 64
auto-accepted functions. If hidden false auto-accepts appeared, derived
withholding risk keys and re-audited.

## Observed

- Base auto **64/68**; old/blind grid false **0**; total stress rows
  **5810**.
- Hidden false auto-accepts found on stress grids: **`A:m3`, `B:m3`**
  (root `not`, arity 1), on type-mismatch numeric inputs to list-kind
  target (`not (pair? x)` vs `equal x ()`).
- Withholding risk key `('not', 1)`: calibrated auto **62/68**, stress
  false **0**.
- Withheld m1/m16 failures detected as expected; m32/m33 pass all six
  stress grids.
- Gate: `G-DLM-DIAG-STRESS-GRID PASS`; suite `V0641-AGENT-ALL-PASS`.

## Interpretation / limits

- Old/blind grids were insufficient to catch the m3 type-mismatch
  discrepancy; stress grids show empirical zero-false claims require
  broader input coverage.
- Calibrated auto 62/68 and hard withholding of `('not',1)` is a
  recommendation; the older v0.0069 rule would still accept m3 via
  old-compatible bypass, so integration requires changing gating to a
  hard withhold for stress-derived keys.
- Full historical `verify.sh` was not rerun; targeted gate only.
