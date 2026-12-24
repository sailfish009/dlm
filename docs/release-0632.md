# dlm v0.0632 — risk-gated auto-accept on recalibrated diagnostic state

Base: `dlm_v0.0631` recalibrated diagnostic state
(`/research/dlm_v0.0631/out/recal_state.l`) + `neurosym_v0.0061`
32-target candidates; runtime `maru_v0.0027`. Prereg: `00-prereg-0632.sh`
(`00-prereg-0632.sha256`). Gate: `G-DLM-DIAG-RISKGATE`; suite
`V0632-AGENT-ALL-PASS`.

## Change / experiment

No retraining/ingestion. Evaluated old-state baseline vs recalibrated state
compatible auto-accept on 64 functions / 145 held forms; audited broad
error-grid false accepts; derived per-root-head risk from the calibration
audit; withheld auto-accept for risky heads only where old state was
incompatible; measured gated auto count, false-grid count, and heldout
fresh-call savings. Save/load parity checked for the persisted recalibrated
state.

## Observed

- Heldout diagnostic accuracy: old **65/145**, recalibrated **87/145**
  (kept unchanged).
- Old-state auto-accept: **22** functions, 0 false-grid, **58/160** held
  rows saved, **102** fresh calls.
- Recalibrated compatible auto-accept: **29** functions, **2** false-grid
  (both root head `=`, keys `A:m16`, `B:m1`).
- Derived risk head set: `{=}`; gated auto-accept (**old-compatible or
  non-risk head**): **26** functions, **0** false-grid.
- Heldout fresh calls: **102 -> 90** (saved **70/160** rows).
- Save/load prediction parity: PASS; no `:mseingest` called.
- Gate: `G-DLM-DIAG-RISKGATE PASS`; suite `V0632-AGENT-ALL-PASS`.

## Notes / limits

- The risk-head set `{=}` is derived from false-grid auto-accepts observed in
  the v0631 calibration audit on this same broad grid; zero false on that
  audit grid does not prove universal semantic safety.
- Class-only diagnostic predictions cannot distinguish semantically different
  predicates with identical output classes; risk gating is a conservative
  policy, and `=`-rooted new-only candidates abstain for oracle verification.
- Full historical `verify.sh` was not rerun; targeted gate only.
