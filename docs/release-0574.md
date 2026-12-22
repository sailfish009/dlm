# dlm 0.0574 — deductive proof graph over a structured Maru LLVM IR subset

Base: dlm_v0.0573 (Maru v0.0006). Pre-registration:
`00-prereg-0574.sh` (`docs/prereg-0574-ir-proof-graph.sha256`), fixed before
runs. This is a bounded structured-IR subset experiment, not full LLVM IR or
hardware semantics.

## Added
- `data/ir/maru_ir_subset.l`: canonical S-expression IR extracted from three
  actual functions in `/research/maru_v0.0006/runtime/maru-socket.ll`:
  - `@memset` (phi/br/gep/trunc/store/icmp)
  - `@strlen` (load/icmp/gep/ptrtoint/sub/phi)
  - `@m_caar.code` (call/tail call/ret)
  - source snippets and SHA-256 provenance in
    `data/ir/maru_subset_source.ll` and fixture function records.
- `src/dlm/ir_proof.l`:
  - proof obligations/rules: unique SSA definitions, defined operands,
    entry/blocks/terminators, CFG branch target/condition type, phi predecessor
    consistency, type checks (gep/trunc/icmp/load/store/ptrtoint/sub/ret/call/
    tailcall), cross-block reachability, tailcall-followed-by-ret rule;
  - proof graph nodes (functions/blocks/values) and edges (cfg/phi/use/tailcall);
  - `:irbuild`, `:irstatus`, `:irsavegraph PATH`, `:irloadgraph PATH` with
    canonical hash/save/load/tamper verification.
- `src/agent/ir_proof_run.l`, `ir_bad_phi_run.l`, `ir_bad_type_run.l`,
  `data/ir/maru_ir_bad_phi.l`, `data/ir/maru_ir_bad_type.l`,
  `tools/run_ir_proof_graph_bench.py`.
- `verify_agent.sh`: `G-LLVM-SUBSET-PROOF-GRAPH`; marker
  `V0574-AGENT-ALL-PASS`.

## Recorded results
- Valid fixture: `functions 3, blocks 8, instrs 24, nodes 31, edges 33,
  rules 5, hash 1467244232`; all proof obligations pass.
- Snapshot save/load: fresh process loads with same nodes/edges/hash; tampered
  hash and bogus snapshot rejected.
- Invalid controls:
  - phi predecessor label changed -> `irbuild fail ... phi predecessor mismatch store at loop`.
  - branch condition changed to i8 `%val8` -> `irbuild fail ... type: br condition %val8 is i8 expected i1`.
- Provenance hashes of all three functions match the actual Maru
  `runtime/maru-socket.ll` snippets.
- `IRGRAPH PASS`; full `bash verify_agent.sh` -> `V0574-AGENT-ALL-PASS`
  (`out/verify_agent_0574.txt`).

## Honest limits
- Only 3 functions / 24 instructions / local structural and type obligations.
  No complete SSA dominance proof, memory/alias/GC/ABI/UB/concurrency or
  hardware semantics; no claim of full LLVM IR understanding.
- Canonical S-expression IR is extracted offline from actual Maru `.ll`; native
  Maru emission/parser integration remains the next stage.
- Proof graph is model-relative evidence; independent oracle currently checks
  source provenance and expected local structure, not full semantic equivalence.
