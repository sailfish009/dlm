# dlm 0.0573 — explicit proof-graph snapshot save/load/verification

Base: dlm_v0.0572 (Maru v0.0006). Pre-registration:
`00-prereg-0573.sh` (`docs/prereg-0573-proof-graph-store.sha256`). This makes
the deductive proof DAG an explicit savable artifact, distinct from LLM-style
parameter checkpoints; no truth claim is attached.

## Added
- `src/dlm/axiom_rev.l`:
  - canonical proof-graph hash (FNV-1a over sorted edges + chronological proof
    steps; steps include base/sym/trans/reflex premises and conclusions);
  - `:axsavegraph TID PATH` — only feasible theories may be saved; writes a
    Lisp-readable snapshot `(axgraph version tid edge-count proof-count hash
    edges proofs)`;
  - `:axloadgraph PATH` — loads in a fresh process, verifies schema/version,
    edge/proof counts, proof-checker validity, stored hash, and recomputed
    closure hash; tampered/malformed snapshots rejected.
- `tools/run_proof_graph_store_bench.py` + `src/agent/axiom_rev_run.l`: live
  REPL save sequence, fresh-process load, tampered-hash snapshot, bogus-format
  snapshot, and infeasible-theory save rejection.
- `verify_agent.sh`: `G-PROOF-GRAPH-STORE`; marker `V0573-AGENT-ALL-PASS`.

## Recorded results
- Constraints produce feasible T1 only; `:axsavegraph T1 out/proof_graph.l`:
  `ok T1 edges 50 proofs 50 hash 3414384904`.
- `:axsavegraph T2 ...` after constraints: `fail infeasible`.
- Fresh process `:axloadgraph out/proof_graph.l`:
  `ok T1 edges 50 proofs 50 hash 3414384904`; proof checker valid; equal hash.
- Tampered hash snapshot -> `axload fail hash`; bogus snapshot -> `axload fail format`.
- Independent Python transitive-closure oracle: T1 edges = 50 and
  `in(paris,europe)` derived.
- `PGSTORE PASS`; full `bash verify_agent.sh` ->
  `V0573-AGENT-ALL-PASS` (`out/verify_agent_0573.txt`).

## Honest limits
- Snapshot stores an explicit derivation graph for a model-relative theory;
  it does not make the theory true. Base facts and closure semantics remain the
  experiment's assumptions.
- Stored snapshot is Lisp-readable and larger than the compressed recipe
  (base + axiom set + constraints); compact regeneration remains available.
- Relation to LLM weight saves: both persist state for later inference, but a
  proof snapshot carries per-edge rule/premise/witness and can be individually
  audited/retracted; LLM weights store distributed statistical priors without
  per-edge proof.
