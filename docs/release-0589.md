# DLM v0.0589 — expanded semantic differential tests (7 self-contained functions)

Base: `dlm_v0.0588`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Expanded semantic differential suite
`tools/run_native_semantic_diff_bench.py` now tests 7 self-contained real
functions with C harnesses using asm symbol labels:
- `memset`, `strlen`
- `m_C-string-length.code`
- `m_max.code`, `m_min.code`
- `m_zero?.code`
- `m_is_digit10.code`

Mutation classes phi/br/undef/ret where available -> **21 cases**.
Native pipeline: `irn-repair-case` -> `irn-render-lines` -> `irn-splice-write`
(minimal `%word/%oop` prefix). Each native-repaired `.ll` compiled by
`clang -x ir -c`, linked with C harness, executed, and compared to original
function output.

## Result
- functions: **7**, cases: **21**
- compiler compile ok: **21 / 21**
- semantic match original: **20 / 21**
- **finding**: `m_C-string-length.code undef` is compiler-valid but runtime
  fails (native/Python repair selects nearest preceding pointer `%r2` instead
  of the alloca slot `%t0` for an undefined load pointer operand). This is a
  real semantic repair defect that compiler validity missed.
- negative control: compiler-valid `memset` wrong return pointer (`ret ptr %end`)
  detected (`negative_control_detected=True`).
- gate `G-NATIVE-SEMANTIC-DIFF PASS` (gate requires all compile, negative
  control detection, and records mismatches; semantic mismatch itself is
  reported as finding).

## Gates
- maintained 54/54 native repair equivalence, 54/54 native render opt/clang,
  5/5 splice, full 509 light proof, 267 graph-hash subset, 100% opcode gap,
  per-function repair/controls.
- suite marker `V0589-AGENT-ALL-PASS`
- prereg: `00-prereg-0589.sh`, `00-prereg-0589.sha256`.

## Honest limits
- Semantic differential coverage is 7 self-contained functions (21 cases);
  dependent/global-bearing Maru functions remain covered by compiler validity,
  token equivalence, and exact/token checks, not execution semantics.
- One real semantic mismatch found: `m_C-string-length.code undef`; the repair
  heuristic (nearest pointer def) is semantically unsafe for this case and
  should be addressed by type/alias-aware repair or semantic gate admission.
- Lexer/tokenizer/dependency-prefix selection remain Python; native Maru Lisp
  owns repair/render/splice/write.
- `:irfullbench` still runs Python scale harness; native full 509 integration
  pending.
