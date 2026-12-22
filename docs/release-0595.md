# DLM v0.0595 — Python-free native Maru Lisp structured LLVM parser

Base: `dlm_v0.0594`. Pre-registration: `00-prereg-0595.sh` / `.sha256`.
Target: `/research/maru_v0.0015/runtime/maru-socket.ll`
(SHA-256 `3dfb3338695b49ad4731bb504269aa347fc056f3ec959f932b4daa7c407cbdcf`).

## Native structured parser
`src/dlm/ir_native_parse.l` converts raw `.ll` lines/tokens into the exact
structured S-expression form consumed by `src/dlm/ir_proof.l`:
- opcodes: `getelementptr`, `alloca`, `load`, `store`, casts
  (`ptrtoint`/`inttoptr`/`bitcast`/`trunc`/`zext`), `icmp`, integer
  arithmetic/bitwise (`add`/`sub`/`mul`/`sdiv`/`and`/`or`/`xor`/`shl`/`ashr`),
  `phi`, `br`, `ret`, `call`/`tailcall`, inline-asm `asmcall`
- function/parameter headers and 593 external signatures
- parser-local tokenizer `lp-tokenize` adds `%"..."` quoted SSA/type tokens
  while leaving the v0593 lexer statistics reference unchanged
- operand/value/per-block records match the Python oracle fixture including
  literal-token, numeric-token, label and external-signature conventions.
  Note: the Python extractor double-quotes non-SSA/non-integer literal tokens
  (`null`, `true`, `false`) through two escaping layers; the native parser
  matches the loaded oracle value exactly so structural equality is 509/509.
- `lp-parse-all` returns `(lpparse ok functions 509 fail 0 first-fail ""
  funcs (...) externals (...))` in flat property/value list form.

## Driver
`src/agent/ir_native_parse_run.l` runs only in Maru Lisp:
1. load pinned Python oracle fixture `out/ir_stream_v0015.l`
   (SHA-256 `b7cb666282df38ec89288c92ff80523044c001be39e6ec3e6f372ea53371990d`)
2. parse raw v0015 `.ll` natively
3. compare all 509 function records (name, ret, params, blocks/instructions)
   and all 593 externals against the oracle fixture
4. run `ir_proof.l` full light-mode proof over the native parsed functions
   with native externals.

Measured output (`out/ir_native_parse_run.txt`, runtime 414 s under
`MARU_ROOT=/research/maru_v0.0006`):
```
@@LPPARSE (lpparse ok functions 509 fail 0 ext 593 blocks 5892 instrs 47980)@@
@@LP-EQUIV (lpequiv ok functions 509 bad 0 externals 593 extbad 0 ext 593)@@
@@NATIVE-PARSE (irparse ok functions 509 fail 0 nodes 46424 edges 51587 first )@@
```

## Gates (zero Python invocation in the new gate command)
- `G-NATIVE-LL-PARSE-EQUIV PASS`: 509 functions / 5892 blocks / 47980
  instructions / 593 externals; `bad 0 extbad 0` vs Python oracle fixture.
- `G-NATIVE-LL-PARSE-PROOF PASS`: native parsed functions accepted by
  `ir_proof.l` 509/509, fail 0, nodes 46424, edges 51587
  (same node/edge counts as the v0592 streaming proof baseline).
- all v0594 and earlier gates retained; suite marker
  `V0595-AGENT-ALL-PASS`.
- gate timeout 600 s; driver runtime 414 s. Reference fixture SHA is checked
  in the gate.

## Caveats / still Python-dependent
- Equivalence is against the Python extractor oracle fixture, not an external
  LLVM ground truth; both consume the same pinned v0015 `.ll`.
- The parser inherits the Python oracle's literal-token double-quote
  representation; `ir_val?` only inspects `%`-prefixed operands, so this does
  not affect proof admission, and it preserves exact structural equality.
- Full streaming proof hash on native parsed data was not run in this gate
  (streaming run over native parse exceeded 500 s); full light-mode proof
  matches the streaming baseline node/edge counts, and exact structural
  equality to the oracle fixture plus `G-STREAM-FULL-HASH` covers the hash
  baseline. Direct native streaming hash is a follow-up measurement.
- Remaining Python in active IR path: dependency-prefix transitive closure,
  benchmark orchestration/C-harness/aggregation (`tools/run_*.py`),
  `:irfullbench` Python scale harness, and legacy tools/tests.

## Full verification
`bash verify_agent.sh` completed with `V0594` and earlier gates plus
`G-NATIVE-LL-PARSE-EQUIV PASS` and `G-NATIVE-LL-PARSE-PROOF PASS`;
final marker `V0595-AGENT-ALL-PASS`. Log: `out/verify_agent_0595.txt`.
