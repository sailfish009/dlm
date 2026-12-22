# DLM v0.0588 — semantic differential tests for native-repaired real functions

Base: `dlm_v0.0587`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Native undef repair fix
`irn-find-undef` now skips phi lines (forward loop-carried values) and phi
labels; this fixes native undef repair on `strlen` where a phi value `%next`
appeared compared to current defs. Native repair equivalence remains 54/54.

## Semantic differential gate
`tools/run_native_semantic_diff_bench.py`:
- selects two real standalone functions with C-observable behavior:
  `memset` and `strlen`;
- for each creates 4 mutation cases (`br`, `undef`, `ret`, `phi`) = 8 cases;
- `src/agent/ir_native_semantic_run.l` runs native `irn-repair-case` ->
  `irn-render-lines` -> `irn-splice-write` (minimal `%word/%oop` prefix);
- compiles each native-repaired `.ll` with `clang -x ir -c`, links a C harness
  (`memset` buffer+return pointer; `strlen` "hello"/empty), runs it, and
  compares stdout with original function behavior.
Results:
- cases: **8** (memset/strlen x phi/br/undef/ret)
- compile ok: **8/8**
- semantic match original: **8/8**
- negative control: compiler-valid `memset` with `ret ptr %end` (wrong return
  pointer) produces different output -> `negative_control_detected=True`
- prereg miss recorded honestly:
  `prereg_expected_memset_ret_mismatch_not_observed; 8/8 semantic match; negative_control verified`
  (native ret repair selected `%dst`, matching original behavior).
- gate `G-NATIVE-SEMANTIC-DIFF PASS`.

## Gates
- new `G-NATIVE-SEMANTIC-DIFF PASS`
- maintained `G-NATIVE-RENDER-REPAIRED` 54/54 opt/clang,
  `G-NATIVE-IR-REPAIR-EQUIV` 54/54, `G-NATIVE-ISOLATION-SPLICE` 5/5, full 509
  light proof, 267 graph-hash subset, 100% opcode gap, per-function repair.
- suite marker `V0588-AGENT-ALL-PASS`
- prereg: `00-prereg-0588.sh`, `00-prereg-0588.sha256`.

## Honest limits
- Semantic differential coverage is only 2 standalone functions x 4 classes =
  8 cases; arbitrary Maru functions with dependencies/globals remain guarded by
  compiler validity and exact/token checks, not execution semantics.
- Negative control demonstrates the harness detects a wrong return value, but
  does not prove semantic preservation for all repairs.
- Lexer/tokenizer/dependency-prefix selection remain Python; native Maru Lisp
  owns repair/render/splice/write.
- `:irfullbench` still runs Python scale harness; native full 509 integration
  pending.
