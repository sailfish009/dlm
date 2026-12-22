# DLM v0.0579 — audit counterexample fixes, type alignment, real subset proof gate

Base: `dlm_v0.0578`. Addresses the v0.0578 audit probes before native Maru port.

## Fixes
1. **Undefined-operand marker independence** (`tools/run_full_ir_per_function_bench.py`):
   - `repair_undef_body` no longer searches the literal `%__missingptr__`; it
     scans SSA operands for names absent from the defined set (params + prior
     defs), excludes the current instruction LHS (including continuation lines
     of multi-line calls), skips phi labels/comments, and repairs with a
     pointer-ish defined value.
   - Control: rename mutation token to `%__other_undef__` -> repair accepted
     (`sentinel_renamed=True`).
   - Undef repair: **414/414** accepted (was 411/414); self-reference
     `m_fatal-prologue`/`m_file-close`/`m_sock-close` failures closed.
2. **BR type-driven repair**:
   - `repair_br_body` inspects condition type for every `br i1`, replacing any
     non-i1 condition with a defined i1 value (position independent).
   - Control: mutate the last `br i1` in a multi-branch function -> accepted
     (`last_br_i1=True`).
   - BR repair: **392/392** accepted, exact 392/392.
3. **RET dominance-scoped repair**:
   - `repair_ret_body` selects return values from entry-block defs plus current
     block defs only; no sibling-branch defs. RET repair: **509/509** accepted
     (was 497/509); exact 1/509 reported separately.
4. **`ir_proof.l` actual IR type alignment**:
   - `alloca` result type registered as `"ptr"`.
   - Type aliases: `ptr`/`%oop`/any `*` pointer type canonicalize to pointer;
     `i64`/`%word` canonicalize to word. `ptrtoint`/`inttoptr`/calls/phi/tailret
     use canonical type equality.
   - `MARU-REAL-SUBSET` extraction: 30 real Maru functions (77 blocks, 393
     instructions) in structured S-expression form -> `ir-build-cmd` ok
     (448 nodes, 418 edges, 5 rules); `opt` valid 30/30; proof-vs-opt
     mismatch **0**; 25 functions skipped by parser/opcode filter recorded.

## Results
| class | applicable | broken reject | repair accept | exact |
|---|---:|---:|---:|---:|
| phi | 363 | 363 | 363 | 363 |
| br | 392 | 392 | 392 | 392 |
| undef | 414 | 414 | 414 | 72 |
| ret | 509 | 509 | 509 | 1 |

- undef purity 414/414 undefined-value diagnostics.
- controls: sentinel_renamed True, last_br_i1 True.
- function split sha256 mod 5; wrong-rule heldout rejected 261/261, 282/282,
  297/297, 348/348; learned mapping exact (`phi`, `br`, `undef`, `ret`).
- exact restoration remains separate: undef 72/414, ret 1/509 (compiler
  validity vs original-value restoration).

## Gates
- `G-FULL-IR-PER-FUNCTION-REPAIR PASS` (updated metrics + controls)
- `G-REPL-IRFULLBENCH PASS` (:irfullbench)
- `G-REAL-IR-SUBSET-PROOF PASS` (30 real functions, mismatch 0)
- `G-FULL-IR-OPCODE-GAP PASS`, `G-TOP-OPCODE-PROOF PASS` (maintained)
- suite marker: `V0579-AGENT-ALL-PASS`
- prereg: `00-prereg-0579.sh`, `00-prereg-0579.sha256`.

## Honest limits
- 30-function subset is a parser/opcode-filtered selection (not random/all 509);
  remaining 25 skipped functions recorded, full 509 structured extraction still
  pending.
- `ir_proof.l` supports top opcode family + existing forms (98.28% instruction
  coverage in gap report); 9 arithmetic opcode kinds/900 instructions remain gap.
- `:irfullbench` still invokes the Python scale harness via `run-program`;
  native Maru Lisp port of isolation/repair operators is next.
- Compiler acceptance verifies well-formedness/type/CFG/phi, not semantic
  preservation of ret/undef repairs.
