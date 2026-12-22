# DLM v0.0577 — full runtime LLVM IR extractor + 509-function applicability/validity gates

Base: `dlm_v0.0576`. First step toward scaling the compiler-verified IR repair
experiment from 3 structured functions to the complete Maru runtime LLVM IR.

## Full extraction
`tools/extract_full_ir.py` parses
`/research/maru_v0.0006/runtime/maru-socket.ll` (SHA-256
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`) and emits
`data/ir/maru_full_meta.l` plus `out/full_ir_extract.json`.

- functions: **509** (509 unique names)
- lines: **62,175**, TAB instruction rows: **52,342**
- real opcode kinds: **23** (`ptrtoint` 8263, `call` 7779, `getelementptr` 6019,
  `load` 6009, `inttoptr` 5909, `br` 5346, `icmp` 3401, `store` 2975,
  `bitcast` 2107, `phi` 1862, `alloca` 995, `ret` 546, plus 11 arithmetic/cast
  opcodes) — inline asm continuation lines are excluded.
- applicability: phi 363 functions, br-i1 392, ret 509, load 404, gep 404.

## Full-file compiler validity and all-function mutation oracle
`tools/run_full_ir_scale_bench.py`:
- `opt -passes=verify -disable-output` on the full 509-function `.ll`: **pass**
- `clang -x ir -c` on the full `.ll`: **pass**
- module-level mutation sweep (apply same error class across every applicable
  function simultaneously, compiler must reject, exact original restore must be
  accepted again):
  - `phi`: 363 functions/sites — reject=True, restore_accept=True, exact=True
  - `br`: 392 functions/sites — reject=True, restore_accept=True, exact=True
  - `ret`: 509 functions/sites — reject=True, restore_accept=True, exact=True
  - `undef` (load/gep use): 414 functions/sites — reject=True,
    restore_accept=True, exact=True
- prereg count notes: prereg expected `opcode_kinds=24` and `load_funcs=405`;
  corrected extraction gives 23 opcode kinds (inline asm continuations excluded;
  tail/musttail folded into `call`) and 404 load functions (the earlier 405
  included the `payload` substring false positive). Recorded as `PREREG-MISS`.

## DLM REPL
`src/dlm/ir_full.l` loads `data/ir/maru_full_meta.l` and adds `:irfullinfo`.
The command checks the 509-function metadata and invokes full-file
`opt -passes=verify` / `clang -x ir -c` via `run-program` from the REPL.
```
@@CMD (irfullinfo ok functions 509 lines 62175 instrs 52342 kinds 23 phi 363 br 392 ret 509 load 404 gep 404 opt true clang true)@@
```
The metadata/validity command uses no Python harness in the REPL process.

## Gates
- `G-FULL-IR-EXTRACTOR PASS`
- `G-FULL-IR-COMPILER-VALID PASS`
- `G-FULL-IR-MUTATION-ORACLE PASS`
- `G-REPL-IRFULLINFO PASS`
- suite marker: `V0577-AGENT-ALL-PASS`

## Honest limits
- The mutation oracle is **module-level aggregate** (all applicable functions
  mutated together in the full module), not yet per-function isolated repair
  measurement or per-function train/test split.
- The extractor and full-file mutation transforms are Python-side scale tools;
  the REPL command uses Maru Lisp metadata + compiler calls. Full structured
  proof-graph extraction for all 509 functions and all 23 opcodes is still next.
- Compiler acceptance verifies well-formedness/type/CFG/phi, not semantic
  preservation of arbitrary transformations. Exact restore here uses the source
  module as reference and is disclosed as a fixture oracle.
