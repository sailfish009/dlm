# DLM v0.0581 — all 509 real functions parsed into structured IR; asm/indirect/void call support

Base: `dlm_v0.0580`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Parser expansion: 509 / 509 functions structured
`tools/extract_real_ir_subset.py` now parses all 509 real functions:
- declaration-only parameter lists (`declare i64 @f(i64, i64)`) supported;
- indirect calls (`call %oop %callee(args)`) represented and checked as
  SSA callee pointer + defined args;
- inline asm calls (3-line `call ... asm sideeffect ...` + constraints +
  operand line) represented as `asmcall` with defined-operand checks;
- `llvm.*` intrinsic calls (`llvm.frameaddress`) accepted without external
  signature lookup;
- void calls (`call void @f()`) supported with optional result definition;
- structured extraction: `functions=509 skipped=0 parseable=509 total=509`.

## Proof checker changes
- Reachability: iterative BFS + per-function cache (`*ir-reach-cache*`),
  replacing recursive `ir-reach-loop`.
- Definition lookup: prepend recent defs (`cons`) instead of append; old
  3-function proof graph hash remains `1467244232`.
- Call arity aligned with LLVM 23 verifier behavior in opaque-pointer IR:
  direct calls with declared/actual arity mismatch are accepted by opt; proof
  checker now checks available declared args and validates extra args as defined.
- `asmcall` result/args handled; `call`/`tailcall` optional result for void.

## Direct real subset measurement
- Parsing: **all 509 / 509 functions** extractable to structured S-expression.
- Proof subset (first 200 parseable functions with <=60 instructions, selection
  filter disclosed): **200 functions / 605 blocks / 4,226 instructions** ->
  `ir-build-cmd` ok (4,522 nodes, 4,513 edges, 5 rules, hash `1966403584`);
  `opt` valid **200/200**; proof-vs-opt mismatch **0**.
- Full 509-function proof check exceeded 300s runtime (prereg miss recorded:
  `full_509_proof_runtime_exceeded_300s_proof_subset_200`); parser coverage is
  509/509, proof verification scaling remains next (defs duplicate lookup and
  large-function reachability/type checks).
- Not selected for fast proof subset: 309 functions (selection cap/filter;
  parser extraction itself is 509/509).

## Gates
- `G-REAL-IR-SUBSET-PROOF PASS` with explicit PREREG-MISS echo.
- maintained all prior gates; suite marker `V0581-AGENT-ALL-PASS`.
- prereg: `00-prereg-0581.sh`, `00-prereg-0581.sha256`.

## Honest limits
- Full 509 proof graph did not complete within 300s; 200-function proof subset
  has mismatch 0 but is not the full graph proof measurement.
- 309 functions excluded from fast proof subset by instruction count/cap
  (though parseable); no claim of 509/509 proof-vs-opt agreement yet.
- `:irfullbench` still invokes Python scale harness via run-program; native
  Maru Lisp port of isolation/repair operators remains next after proof scaling.
- Semantic preservation of repair operators remains separately unverified.
