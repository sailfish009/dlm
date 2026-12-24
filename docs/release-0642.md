# dlm v0.0642 — equality boundary (NEGATIVE PREREG MISS)

Base: `dlm_v0.0641` stress audit + `neurosym_v0.0069` fresh
34-target / 68-function candidates; runtime `maru_v0.0027`. Prereg:
`00-prereg-0642.sh` (`00-prereg-0642.sha256`). Target gate:
`G-DLM-DIAG-EQUALITY-BOUNDARY`. **Gate result: FAIL (prereg miss)**.

## Prereg prediction vs actual

Prereg predicted m1 passes numeric domain and fails type-mismatch while
m16 passes old/blind grids and fails numeric counterexamples. Actual
measurement shows **both m1 and m16 also fail the old/blind grids on
type-mismatch rows**:

- `A:m1`/`B:m1`: old grid fails 3 rows, blind grid fails 4 rows (e.g.,
  `0 ()`: target returns `()`, candidate `=` errors); numeric typed rows
  fail 0/10.
- `A:m16`/`B:m16`: old grid fails 2 rows (e.g., `3 (list 1 2)`), blind
  grid fails 1 row (`4 (list 5 6)`); numeric typed rows fail 4/10 with
  counterexample `2 1` (target `()`, candidate `true`); active n,n probe
  fails 6 rows; extended probe fails 9 rows.
- m1 extended probe fails 4 rows (e.g., `0 ()`); active numeric probe
  passes 0 failures, so type-mismatch extension is required to expose m1.

Therefore the single prereg check `old_blind_pass_all_m1_m16` failed, and
the gate output records `PREREG-MISS old_blind_pass_all_m1_m16` /
`G-DLM-DIAG-EQUALITY-BOUNDARY FAIL`.

## Confirmed boundary findings

- Both m1 and m16 remain non-auto under root-key `('=',2)` withholding;
  stress-calibrated hard withhold `('not',1)` gives auto **62/68**.
- m1 is numerically equivalent on n,n typed rows and fails only on
  type-mismatch inputs; type-total/error-parity and extended probe guards
  detect it.
- m16 fails numeric counterexample `2 1`, active probe, and type-mismatch
  rows; class-only / observed-row exact lookup cannot certify it (exact
  lookup hits 7/9 and 5/7 observed forms for A/B m16; hits do not imply
  semantic safety).
- Probe-exactness guard: active probe fails only m16 pair; extended
  mismatch probe fails m1 pair + m16 pair; all 64 base-auto functions pass
  extended probe (and 62 stress-calibrated auto remain safe). No auto
  recovery is justified from class-only or type/value features on
  observed rows.
- No ingestion/model change: `:mseingest` absent.

## Artifacts

- Prereg: `00-prereg-0642.sh` (sha256 OK)
- Audit JSON: `out/diag_equality_boundary_audit.json`
- Gate output: `out/final_verify_0642.txt` (**FAIL, negative prereg miss**)
- Reproduce: `python3 tools/run_diag_equality_boundary.py`

## Limits

- Negative result kept intentionally; the old/blind prediction error is
  disclosed rather than hidden. The gate failure is due to prereg
  prediction mismatch, not an unsafe auto-accept in the current policy.
- Full historical `verify.sh` was not rerun; targeted gate only.
