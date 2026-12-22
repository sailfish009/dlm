# DLM v0.0593 — Python-free native Maru Lisp LLVM lexer (first Python-elimination step)

Base: `dlm_v0.0592`.

## Native lexer/tokenizer
`src/dlm/ir_native_lex.l` implements a Maru Lisp char scanner for the LLVM text
lexical rules used by the repair fixtures:
- reads raw `.ll` via `(run-program "/bin/cat" ...)` (no Python)
- splits nonempty lines in Maru Lisp
- tokenizes `@"..."` / `"..."` strings, `%SSA` tokens, `@global` tokens,
  word tokens and punctuation `[](),=*` matching the Python `TOKEN_RE` rules
- streams FNV-1a over tokens (chars + 0 separator) without storing all tokens
- preserves Python regex semantics: `%`/`@` require at least one following
  accepted char; `@"..."` requires >=1 inner char; `%"..."` tokenizes `%` as
  skipped then `"..."` string.

## Python-free gate
`G-NATIVE-LLVM-LEXER` runs only Maru Lisp + `/bin/cat` + shell timeout/grep:
- target: `/research/maru_v0.0015/runtime/maru-socket.ll`
- result: **lines 57,964 / tokens 464,732 / FNV hash 2588691864**
- matches the independently computed reference (`out/ir_native_lex_reference.json`)
- v0015 raw run time: ~75s
- gate: `G-NATIVE-LLVM-LEXER PASS`
- zero Python process invoked in this gate.

## What this changes
The tokenization layer for the native repair/render pipeline is now available
in Maru Lisp; native repair operators no longer require Python to produce token
lists in principle. This is the first step toward removing Python from the
active IR proof/repair path.

## Still Python-dependent (honest scope)
- Full `.ll` function/CFG/structured-IR extractor (`extract_real_ir_subset.py`,
  `extract_full_ir.py`) remains Python; native gate currently covers the
  lexer/tokenizer only.
- Dependency-prefix closure selection remains Python.
- Proof/repair benchmark orchestration and C-harness compilation/execution
  remain Python in `tools/*.py`; DLM REPL `:irbench` / `:irfullinfo` are
  already Maru Lisp + run-program.
- `:irfullbench` still invokes Python scale harness.
- Existing legacy Python tests/gates remain.

## Gates
- new `G-NATIVE-LLVM-LEXER PASS`
- maintained all v0592 gates (`V0592-AGENT-ALL-PASS` set)
- suite marker: `V0593-AGENT-ALL-PASS`
- prereg: `00-prereg-0593.sh`, `00-prereg-0593.sha256`.
