# DLM v0.0594 — Python-free native Maru Lisp raw-LLVM function extractor + isolation splicer

Base: `dlm_v0.0593`. Pre-registration: `00-prereg-0594.sh` / `.sha256`.

## Native parser/isolation module
`src/dlm/ir_native_ll.l` implements:
- raw `.ll` reading via `run-program "/bin/cat"` and native line splitting
- function boundary extraction (`509` functions; header name/hash, module lines)
- function declaration generation from `define` headers (linkage modifiers removed, `declare` emitted)
- `ll-isolate-write`: module lines + declarations for all functions except target + target body
- external `@main`/`@_start` aliases excluded by exact prefix matching (not substring, avoiding accidental filtering of compiler-source global strings)
- `ll-name-hash` over function names.

## Python-free gate
`G-NATIVE-LL-PARSER-ISO` invokes only Maru Lisp + `opt` + `clang` + shell:
- parsed: **509 functions**, **2891 module lines**, name-hash **1038376643**, first `memset`, last `m_gc/print-statistics.code`
- 5 sample isolated modules (`memset`, `strlen`, `m_max.code`, `m_C-string-length.code`, `m_set-car.code`):
  - `opt -passes=verify` **5/5**
  - `clang -x ir -c` **5/5**
- **zero Python invocation** in this gate.

## Gates
- new `G-NATIVE-LL-PARSER-ISO PASS`
- maintained `G-NATIVE-LLVM-LEXER PASS` and all v0592/v0593 gates
- suite marker: `V0594-AGENT-ALL-PASS`.

## Still Python-dependent
- Structured instruction parser (topic AST for `ir_proof.l`) remains Python.
- Dependency-prefix closure (referenced globals/declarations transitivity) remains Python; current native isolation uses common module-level+all-declarations splice (works and opt/clang passes).
- Benchmark orchestration/C-harness and `:irfullbench` scale harness remain Python.
- Legacy tests/tools remain Python.
