# DLM v0.0592 — v0015 full IR streaming hash, adversarial soundness probes, v0015 semantic diff

Base: `dlm_v0.0591`. Pre-registration: `00-prereg-0592.sh` / `.sha256`.

## Monitored targets
- v0006: `/research/maru_v0.0006/runtime/maru-socket.ll` SHA `ddd92d90...` (62,175 lines, 509 functions, 52,342 TAB instrs).
- v0015: `/research/maru_v0.0015/runtime/maru-socket.ll` SHA `3dfb3338...` (57,972 lines, 509 functions, 48,139 TAB instrs; opaque pointer).

## 1. Streaming full-509 proof hash (`G-STREAM-FULL-HASH`)
`src/dlm/ir_proof.l` now has per-function streaming FNV state (`*ir-stream-mode*`, `ir-node!`/`ir-edge!` feed values without accumulating node/edge lists; O(1) graph memory). `tools/run_stream_hash_bench.py` generates full 509 structured fixtures for both targets and runs the native Maru Lisp proof checker driver:
- v0006: **509/509 pass, 0 fail**, nodes 50,627, edges 54,132, module hash `3346213768`, elapsed `197.4s`
- v0015: **509/509 pass, 0 fail**, nodes 46,424, edges 51,587, module hash `3539635399`, elapsed `175.2s`
- common functions 509, changed function hashes **434**
- per-function TSV and JSON delta artifacts: `out/ir_stream_v0006.tsv`, `out/ir_stream_v0015.tsv`, `out/stream_hash_bench.json`
- Gate uses `--reuse` on the recorded full-run artifacts to keep verify time bounded; the full run was executed once with real Maru processes (elapsed recorded above).

## 2. Adversarial soundness-gap probes (`G-ADVERSARIAL-SOUNDNESS`)
`tools/run_adversarial_ir_probe.py` constructs opt-rejected mutations and measures proof-checker false acceptance:
- baseline (before v0592 fixes): **3 false acceptances** —
  - dominance violation (`non-dominating/reachability`)
  - `icmp i64 %x, null` (`icmp null requires pointer type`)
  - `%r = call void %fp()` (`void call cannot have a name`)
- fixes in `ir_proof.l`:
  - `ir-dominates?` + `ir-reach-avoid` replaces reachability with true CFG dominance (cached)
  - `icmp` null operand requires pointer type
  - void call cannot have a named result
  - guarded literal operands in `ret`/`br` checks
- after fixes: **false_acceptance=0 PASS** on all 3 probes; old 3-function hash `1467244232` preserved.

## 3. v0015 semantic differential + def-use role repair
- `tools/run_native_semantic_diff_bench.py` with `DLM_IR_PATH=v0015` on 18 self-contained functions / 46 cases:
  - compiler ok **46/46**
  - semantic match **43/46** (v0006: **46/46**)
  - fixed: `m_set-car.code undef`, `m_set-cdr.code undef` (store-value role constraint: avoid candidates already used as `store` value; undef heuristic also prefers non-inttoptr address defs, falls back safely)
  - remaining findings recorded: `m_gc/object-size.code undef` (v0015 GEP base originally inttoptr, heuristic picks `%obj` param), `m_set-car.code ret`, `m_set-cdr.code ret` (ret-value selection chooses `%r1` boxed constant instead of `%value`)
  - negative bad-ret control detected.
- Full per-function regression:
  - v0006: undef accept **414/414**, purity 414/414, exact restoration **299/414** (was 264).
  - v0015: baseline **509/509**, undef accept **414/414**, purity 414/414, exact **290/414**, controls PASS.

## 4. Residual 12-function audit (`G-RESIDUAL-12-AUDIT`)
`tools/audit_residual_12_functions.py` on v0015:
- **12 functions**, **17 `%"<target-function>"*` bitcasts**, **17 opaque indirect calls**
- 6 explicit assumptions recorded in `out/residual_12_audit.json`:
  - target-function layout is compiler-defined
  - bitcast is field-layout cast
  - program-code field load yields callable `%oop`
  - opaque pointer verifier does not check indirect signature/arity
  - runtime/method dispatch must enforce arity/types externally
  - no call-site function-type certificate exists for these 17 indirect calls
- functions: `m_long->string/emit.code`, `m_main/common.code`, `m_array-binary-search.code`, `m_positive-long->string.code`, `m_$at-end?.code`, `m_$peek.code`, `m_$next.code`, `m_$put.code`, `m_$put-all.code`, `m_apply.code`, `m_call-x86-64-machine-code.code`, `m_populate-env-with-maru-primitives.code`.

## Gates
- new `G-STREAM-FULL-HASH`, `G-ADVERSARIAL-SOUNDNESS`, `G-V0015-SEMANTIC-DIFF`, `G-V0015-PER-FUNCTION-REPAIR`, `G-RESIDUAL-12-AUDIT`
- updated `G-NATIVE-SEMANTIC-DIFF` (v0006 46/46), `G-FULL-IR-PER-FUNCTION-REPAIR` (undef exact 299)
- suite marker: **`V0592-AGENT-ALL-PASS`**

## Honest limits
- Streaming hash gate uses recorded full-run artifacts (`--reuse`); v0006/v0015 full runs were executed in this version (197.4s/175.2s).
- Full 509 proof still uses light/streaming bookkeeping; full graph hash for all 509 is represented by per-function streaming hash, not the old in-memory node/edge graph hash; 267-function subset retains full graph serialization/hash.
- v0015 semantic differential has 3 remaining findings (m_gc/object-size undef, m_set-car/cdr ret); v0015 opaque-pointer changed semantic behavior of some repairs.
- Lexer/tokenizer/dependency-prefix selection and C-harness orchestration remain Python; native Maru Lisp owns proof/repair/render/splice/write.
- Opaque indirect call signature is not verifiable by LLVM opaque-pointer verifier; assumptions are explicit, not proven.
