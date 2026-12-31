# dlm_v0.0887 — native Maru eventstore issues Lean-kernel frame certificate and invokes Lean via `run-program`

## Scope
- Base: `dlm_v0.0886` frozen; only `src/dlm/eventstore.l` changed plus new Lean files (`lean/MaruSemanticsProofStore0067.lean` copied frozen from `/research/maru_v0.0071/lean/`, `lean/MaruTraceBase0887.lean` same minus `#print axioms`).
- Gate `G-DLM-LEAN-TRACE-CERT-0887` in shell `verify.sh` (no Python), suite `V0887-DLM-LEAN-TRACE-CERT-ALL-PASS`; all **36 checks PASS**.
- Lean toolchain `/research/toolchain/lean-4.28.0-linux/bin/lean`; `LEAN_PATH` points to frozen `/research/maru_v0.0071/vendor/lean-nano-llvm-alias-0067/.lake/build/lib/lean`.

## Native Maru → Lean checker flow
- `:eslean` in `eventstore.l`:
  1. reads `lean/MaruTraceBase0887.lean` (imports + definitions + 15 v0067 theorems, no print lines);
  2. generates `out/dlm_lean_cert_0887.lean` with:
     - `certCallerIds : List AllocId := [9001]`
     - `certWrites : List (AllocId × Nat × Array MemByte) := [(seq,0,Array.replicate 1 MemByte.zero) ...]` for each current event;
     - `theorem cert_outside : ∀ w ∈ certWrites, w.1 ∉ certCallerIds := by decide`
     - `def certProof := dlm_proof_store_writes_preserve_answers ({} : MemoryState) certWrites certCallerIds cert_outside`
     - `#print axioms certProof` and `#eval IO.println "LEAN_CERT_OK"`;
  3. invokes Lean via Maru `run-program` (path `lean`, arg generated file), captures stdout via `'string`, writes `out/dlm_lean_check_0887.log`, and returns `eslean ok|events=N|lean_ok=1|axioms=1|bad=0` only when `LEAN_CERT_OK`, axioms line, and no `sorryAx`/`Lean.ofReduceBool`/`trustCompiler`/`error:`.
- Native trace: `:gremember I like cobalt.`; `I drink coffee.`; `I like cobalt.`; `esverify ok|3|h3`; `:gtalk What do I like?` answers cobalt; unmatched question abstains; `:eslean` → `ok|events=3|lean_ok=1|axioms=1|bad=0`; `esstatus seq=3|active=2|retracted=0|last=h3`.
- Lean log: `'certProof' depends on axioms: [propext, Quot.sound]` and `LEAN_CERT_OK`; no forbidden markers. Independent shell `sha256sum` oracle recomputed h1..h3; generated cert source and log hashes recorded.
- Implementation note: Maru `vl-write-file` recursive writer truncated a ~9KB generated Lean file at 1.6KB; replaced with iterative byte writer `es-write-file` inside `eventstore.l` (native Maru only), then full 9.3KB cert written and Lean checked.

## Limits
- Certificate models each event as a write with aid=event seq outside fixed caller id 9001, using empty concrete MemoryState; it proves the Lean memory-frame theorem application for the concrete trace shape, and binds event count/source hash chain via Maru. It does not yet map actual DLM heap allocation IDs/byte payloads into Lean `MemoryState`, nor run Lean online per dialogue turn (invoked on demand).
- `cert_outside` is decided by kernel reduction; `certProof` uses standard axioms only. Gate PASS certifies native Maru→Lean orchestration and concrete frame proof; not Turing humanness.
