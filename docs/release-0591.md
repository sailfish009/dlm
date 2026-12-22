# DLM v0.0591 — expanded semantic differential suite (18 functions / 46 cases)

Base: `dlm_v0.0590`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Expanded semantic differential
`tools/run_native_semantic_diff_bench.py` now covers **18 self-contained real
functions** with C harnesses via asm symbol labels:
- previous 7: memset, strlen, m_C-string-length.code, m_max.code, m_min.code,
  m_zero?.code, m_is_digit10.code
- added 11: m_digit->char.code, m_is_alpha.code, m_is_blank.code,
  m_lower-cell->long.code, m_%bitwise-shift.code, m_string-length.code,
  m_array-length.code, m_memory-block/length.code, m_gc/object-size.code,
  m_set-car.code, m_set-cdr.code

Each function gets mutation classes (phi/br/undef/ret where available) ->
**46 cases**; native `irn-repair-case` -> `irn-render-lines` -> `irn-splice-write`
with minimal `%word/%oop` prefix; compile/link/execute C harness compare
original vs native-repaired behavior.

## Result
- functions: **18**, cases: **46**
- compiler compile ok: **46 / 46**
- semantic match original: **44 / 46**
- **two findings**: `m_set-car.code undef` and `m_set-cdr.code undef` are
  compiler-valid but runtime fail. Both are equal-type parameter ambiguities:
  mutation on bitcast source `%pair` repaired to nearest same-type preceding
  parameter `%value`; types/operator-kind alone cannot distinguish the intended
  pointer parameter. (Original `%pair` vs `%value` are both `%oop` params.)
- negative control (`memset` wrong ret pointer) detected.
- `G-NATIVE-SEMANTIC-DIFF PASS` with explicit `NATIVE-SEM FINDING` lines.

## Gates
- maintained native repair 54/54, native render 54/54 opt/clang, native
  isolation 5/5, full 509 light proof, 267 graph hash subset, 100% opcode gap,
  per-function repair controls
- suite marker `V0591-AGENT-ALL-PASS`
- prereg: `00-prereg-0591.sh`, `00-prereg-0591.sha256`.

## Honest limits
- Semantic differential coverage is 18 self-contained functions / 46 cases;
  dependent/global-bearing functions remain covered by compiler validity,
  token/exact checks.
- Two compiler-valid semantic failures remain; nearest-pointer repair is
  ambiguous among equal-type parameters without richer provenance/alias
  information.
- Lexer/tokenizer/dependency-prefix selection remain Python; native Maru Lisp
  owns repair/render/splice/write.
- `:irfullbench` still invokes Python scale harness via REPL.
