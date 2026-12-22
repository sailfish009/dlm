# DLM v0.0586 — native Maru Lisp LLVM renderer + native-repaired module compiler check

Base: `dlm_v0.0585`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Native renderer
`src/dlm/ir_native.l` adds `irn-render-tokens`, `irn-render-lines`:
- token spacing rules for punctuation (`(`, `)`, `,`, `[`, `]`, `*`, `=`)
- header `define ... {`, labels `name:`, blank/closing lines
- combined with existing `irn-repair-case` (br/undef/ret/phi) and
  `irn-splice-write`.

## Native-repaired isolated module gate
`tools/run_native_render_bench.py` selects 4 real function cases (one each
for br/undef/ret/phi), generates tokenized broken bodies + Python isolated
prefix line fixture, and `src/agent/ir_native_render_run.l` performs native
repair -> native render -> native splice/write `.ll`.
Results:
- cases: **4** (br, undef, ret, phi)
- native rendered body token-match to Python repaired lines: **4/4**
- `opt -passes=verify`: **4/4**
- `clang -x ir -c`: **4/4**
- gate `G-NATIVE-RENDER-REPAIRED PASS`.

## Gates
- new `G-NATIVE-RENDER-REPAIRED PASS`
- maintained `G-NATIVE-IR-REPAIR-EQUIV` (54/54), `G-NATIVE-ISOLATION-SPLICE`
  (5/5), full 509 light proof, 267 graph-hash subset, 100% opcode gap, etc.
- suite marker `V0586-AGENT-ALL-PASS`
- prereg: `00-prereg-0586.sh`, `00-prereg-0586.sha256`.

## Honest limits
- Gate covers 4 native-rendered repaired modules (one per class); full 54-case
  repair sample compiler check is next.
- Lexer/tokenization and dependency-prefix selection remain Python; native
  Maru Lisp now owns repair operators, rendering, and line splice/write.
- `:irfullbench` still invokes Python scale harness; native full 509 port
  pending.
- Semantic preservation of repair operators still separately unverified.
