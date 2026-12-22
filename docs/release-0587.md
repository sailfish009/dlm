# DLM v0.0587 — all 54 native repair cases native-rendered and compiler-checked

Base: `dlm_v0.0586`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Native writer fix
`irn-write-lines`/`irn-write-str` in `src/dlm/ir_native.l` uses an iterative
`file-write-byte` loop instead of recursive `wstr`; this avoids the 10,001
recursion guard on the 34KB embedded source global line in the shared module
prefix. `*` is now tokenized separately so type pointer renderer emits
`[0 x %oop]*` / `%oop*` correctly.

## Shared module fixture + native splice-common
`tools/run_native_render_bench.py` builds one shared module-level line list +
all function declarations (excluding extern aliases), and selects all **54**
native repair-safe cases (br 7, undef 7, ret 20, phi 20). Native driver
`src/agent/ir_native_render_run.l` performs:
1. `irn-repair-case` (native operator)
2. `irn-render-lines` (native token->LLVM text)
3. `irn-splice-common` (native module+declarations excluding target + rendered body)
4. writes `.ll` via iterative native writer.

## Result
- cases: **54** (br 7 / undef 7 / ret 20 / phi 20)
- token-match to Python repaired body lines: **54 / 54**
- `opt -passes=verify`: **54 / 54**
- `clang -x ir -c`: **54 / 54**
- gate: `G-NATIVE-RENDER-REPAIRED PASS`
- elapsed render+compile gate: practical (native driver + 54 opt/clang calls)

## Gates
- updated `G-NATIVE-RENDER-REPAIRED PASS` (54/54)
- maintained `G-NATIVE-IR-REPAIR-EQUIV` 54/54,
  `G-NATIVE-ISOLATION-SPLICE` 5/5, full 509 light proof, 267 graph-hash
  subset, 100% opcode gap, per-function repair/controls.
- suite marker `V0587-AGENT-ALL-PASS`
- prereg: `00-prereg-0587.sh`, `00-prereg-0587.sha256`.

## Honest limits
- Lexer/tokenizer and dependency-prefix selection remain Python; native
  Maru Lisp owns repair operators, renderer, declaration filtering, splice,
  and file writing.
- Native render/compiler gate covers 54 safe-filtered cases, not all 509
  mutated cases.
- `:irfullbench` still invokes Python scale harness; native full 509 port
  pending.
- Semantic preservation of repair operators still separately unverified.
