# DLM v0.0578 — audited undef fix + per-function isolated full-IR repair benchmark

Base: `dlm_v0.0577`. Addresses the v0.0577 audit findings before `:irfullbench`.

## Fixes
### 1. `mutate_undef` purity
`tools/run_full_ir_per_function_bench.py` now selects only actual pointer-ish
SSA value operands (excluding the result LHS, type tokens such as `%oop`,
`%word`, `%"<...>"`, and label tokens). All **414/414** broken isolated
functions produce LLVM verifier `use of undefined value '%__missingptr__'`
diagnostics; zero type-token substitutions.

### 2. Function-level isolation splice
Each function is isolated by splicing the module types/declarations, the
transitive closure of referenced globals, `declare` declarations for all other
functions, and the single target function body. The full 509-function baseline
isolated set passes `opt -passes=verify`: **509/509**.

### 3. Per-function mutation + real repair operator
Repair operators operate on the broken function body only and never restore the
reference string:
- `phi`: rebuild phi incoming labels from CFG predecessors (duplicate/mismatched
  label → missing predecessor).
- `br`: replace non-i1 branch condition with nearest preceding defined i1 value.
- `undef`: replace `%__missingptr__` with nearest preceding pointer-ish def.
- `ret`: insert `ret <ret_ty> ...` into the block with missing terminator using
  return type and last matching def / null / 0.
Results (compiler verifier oracle `opt -passes=verify`):
| class | applicable | broken rejected | repaired accepted | accept rate | exact | exact rate |
|---|---:|---:|---:|---:|---:|---:|
| phi | 363 | 363 | 363 | 1.0000 | 363 | 1.0000 |
| br | 392 | 392 | 392 | 1.0000 | 392 | 1.0000 |
| undef | 414 | 414 | 411 | 0.9928 | 70 | 0.1691 |
| ret | 509 | 509 | 497 | 0.9764 | 1 | 0.0020 |

`exact` measures equality to the original body; it is reported separately from
compiler acceptance. `undef`/`ret` repairs restore compiler validity without
necessarily selecting the original value (e.g. ret returns a different
type-compatible value). This is an honest semantic-repair limit.

### 4. Train/heldout split and wrong-rule controls
Heldout split preregistered as `sha256(function_name) % 5 == 0`:
- phi 276 train / 87 heldout
- br 298 / 94
- undef 315 / 99
- ret 393 / 116
Training sample selects the unique best operator per class:
`phi->phi`, `br->br`, `undef->undef`, `ret->ret`.
Wrong-class repair operators on heldout are rejected 261/261 (phi), 282/282 (br),
297/297 (undef), 348/348 (ret).

### 5. Top-opcode proof checker step
`src/dlm/ir_proof.l` extended for `alloca`, `inttoptr`, `bitcast` in addition to
existing `ptrtoint`, `store`, `gep`, `load`, `phi`, `br`, `ret`, calls.
- `data/ir/maru_top_ops.l` fixture: proof graph ok (1 function, 7 instrs,
  8 nodes, 6 edges).
- automatic opcode gap report: proof checker covers **51,283 / 52,183 =
  98.28%** of full IR instruction rows; top5 family
  `ptrtoint/inttoptr/bitcast/alloca/store` supported (20,249 rows); remaining
  9 arithmetic kinds / 900 rows recorded as gap.

## REPL
```
./repl.sh
:irfullbench
```
`:irfullbench` executes `tools/run_full_ir_per_function_bench.py` and returns
`@@CMD (irfullbench PASS ... )@@`; `:irfullinfo` remains for metadata/validity.
The full benchmark is Python-side full-module parsing/splice; Maru Lisp owns the
REPL command/result loading and structured proof/repair layer (`:irbench`).

## Gates
- `G-FULL-IR-OPCODE-GAP PASS`
- `G-TOP-OPCODE-PROOF PASS`
- `G-REPL-IRFULLBENCH PASS`
- `G-FULL-IR-PER-FUNCTION-REPAIR PASS`
- suite marker: `V0578-AGENT-ALL-PASS`
- prereg: `00-prereg-0578.sh`, `00-prereg-0578.sha256`; source IR fixed to
  `/research/maru_v0.0006/runtime/maru-socket.ll` SHA
  `ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`
  (maru_v0.0015 opaque-pointer IR excluded from this gate).

## Honest limits
- Function isolation includes module globals/declarations and all function
  declarations, but mutations/repair remain text/line-level; no full SSA/CFG
  type checker for all 23 opcodes in `ir_proof.l` yet (gap is the 9 arithmetic
  kinds / 900 rows).
- `exact` restoration for undef/ret is low; compiler acceptance measures
  well-formedness/type validity, not semantic preservation. Differential tests
  are required before treating ret/undef repairs as semantics-preserving.
- `:irfullbench` runs the Python scale harness inside the REPL via `run-program`;
  moving the full extractor/splice/repair operators into native Maru Lisp is
  still next work.
