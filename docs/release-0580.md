# DLM v0.0580 — arithmetic opcode gap closed + 200-function real structured proof subset

Base: `dlm_v0.0579`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Opcode gap closure (100%)
`src/dlm/ir_proof.l` now handles arithmetic/cast forms:
- `add`, `sub`, `mul`, `sdiv`, `and`, `or`, `xor`, `shl`, `ashr`, `zext`
  (plus previous `ptrtoint`, `inttoptr`, `bitcast`, `alloca`, `store`, `gep`,
  `load`, `phi`, `br`, `ret`, calls).
- type rules aligned:
  - pointer family: `ptr`, `%oop`, any `*` pointer type -> canonical pointer;
  - word/integer family: `%word`/`i64` canonical, `i1/i8/i16/i32` integer allowed
    for inttoptr/ptrtoint source/target.
- `ir-graph-hash` replaced recursive string concatenation with streamed FNV
  over the same serialized token stream; 3-function old graph hash remains
  `1467244232` (regression preserved) while 200-function proof verification
  becomes ~6s instead of >60s.
- automatic gap report: **51,283 -> 52,183 / 52,183 = 100.00%** coverage,
  gap kinds 0, gap instructions 0.

## Real structured proof subset expanded 30 -> 200
`tools/extract_real_ir_subset.py` now parses arithmetic forms and selects
200 parseable functions with <=60 instructions (selection filter not random;
recorded as such), extracting **200 functions / 634 blocks / 4,433 instrs**
into `data/ir/maru_real_subset.l`.

Direct proof-vs-opt measurement:
- `ir-build-cmd` ok: functions 200, blocks 634, instrs 4,433, nodes 4,692,
  edges 4,721, rules 5, hash `3114163284`
- `opt` valid: 200/200
- proof-vs-opt mismatch: **0**
- not selected/parser-filtered functions: 309 of 509 (recorded; full 509
  structured extraction and remaining parser coverage next).

## Gates
- `G-FULL-IR-OPCODE-GAP PASS` (100% opcode coverage; gap none)
- `G-REAL-IR-SUBSET-PROOF PASS` (200/200 proof, opt 200/200, mismatch 0)
- maintained: `G-TOP-OPCODE-PROOF`, `G-FULL-IR-PER-FUNCTION-REPAIR`,
  `G-REPL-IRFULLBENCH`, all v0579 controls (sentinel rename, last BR, etc.)
- suite marker: `V0580-AGENT-ALL-PASS`
- prereg: `00-prereg-0580.sh`, `00-prereg-0580.sha256`.

## Honest limits
- 200-function subset uses parser/size selection (<=60 instrs) among 509; not
  all 368 parser-acceptable functions or all 509 functions yet. Larger functions
  expose slow reachability and one call-arity proof mismatch (`m_$put-all.code`)
  in the full parseable set; those remain next.
- `:irfullbench` still runs Python scale harness via run-program; native Maru
  port of isolation/repair operators remains next after full structured subset.
- Compiler acceptance checks well-formedness/type/CFG/phi; semantic preservation
  of repair operators is not proven (exact restoration still reported separately).
