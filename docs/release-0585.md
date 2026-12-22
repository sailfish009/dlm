# DLM v0.0585 — native Maru Lisp phi repair + staged native isolation splicer

Base: `dlm_v0.0584`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Native phi repair
`src/dlm/ir_native.l` now implements token-level `irn-phi-repair`:
- CFG predecessor extraction from tokenized labels/branch targets;
- phi pair label positions (`[...]` tokens), multiset comparison against CFG
  predecessors;
- duplicate/mismatched predecessor repair preserving valid labels and filling
  missing predecessor labels in order (same semantics as Python reference).
- all four operators now native: br, undef, ret, phi.

Repair equivalence gate (`tools/run_native_ir_repair_bench.py` +
`src/agent/ir_native_repair_run.l`):
- safe real functions: 54 cases: br 7, undef 7, ret 20, phi 20
- exact token equality: **54/54**, mismatch **0**
- gate `G-NATIVE-IR-REPAIR-EQUIV PASS`.

## Staged native isolation splicer/writer
`tools/run_native_isolation_bench.py` selects 5 real functions, emits a
line-string fixture (prefix + function body), and `src/dlm/ir_native.l`
splices/writes `.ll` files natively via `irn-splice-write` (file-open/wstr).
Python still performs dependency/prefix selection; native Lisp owns final
line splice and file emission.
- cases: 5
- native output text match to Python isolated module: **5/5**
- `opt -passes=verify`: **5/5**
- `clang -x ir -c`: **5/5**
- gate `G-NATIVE-ISOLATION-SPLICE PASS`.

## Gates
- updated `G-NATIVE-IR-REPAIR-EQUIV PASS` (54/54 incl. phi)
- new `G-NATIVE-ISOLATION-SPLICE PASS`
- maintained all v0583/v0584 gates including full 509 light proof,
  267-subset graph hash, 100% opcode gap, per-function repair/controls
- suite marker `V0585-AGENT-ALL-PASS`
- prereg: `00-prereg-0585.sh`, `00-prereg-0585.sha256`.

## Honest limits
- Lexer/tokenizer and dependency-prefix selection remain Python; native
  Maru Lisp implements four repair operators + line splice/write.
- Native phi/repair output verified by token equality; native isolation output
  verified by exact text + opt/clang on 5 functions.
- Native-rendered `.ll` from arbitrary native repair output is still next step.
- `:irfullbench` remains Python scale harness; native full 509 port pending.
- Semantic preservation of repair operators still separately unverified.
