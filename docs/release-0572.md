# dlm 0.0572 — competing axiom theories, proof graphs, underdetermination, revision

Base: dlm_v0.0571 (Maru v0.0006). Pre-registration:
`00-prereg-0572.sh` (`docs/prereg-0572-axiom-rev.sha256`), fixed before runs.
No external truth graph is claimed; constraints are experiment-supplied
observations over the real cached `geo_0528` web facts.

## Added
- `src/dlm/axiom_rev.l`:
  - base observations: 29 unique `in(x,y)` atoms from `data/web/geo_0528_facts.l`
    (65 live-fetched Wikipedia facts with provenance).
  - five competing axiom theories generating explicit edge/proof DAGs:
    `T0` base only, `T1` transitive_in, `T2` symmetric_in, `T3`
    transitive+symmetric, `T4` blind reflexivity proposal.
  - chronological proof records `base/sym/trans/reflex` and proof checker;
    negative/positive observation constraints; feasible-set status,
    underdetermination flag, revision count, graph edge/derived/rule counts.
  - commands `:axreset`, `:axeval`, `:axstatus`, `:axneg A B`, `:axpos A B`;
    state persists via hooks.
- `src/agent/axiom_rev_run.l` + `tools/run_axiom_revision_bench.py`.
- `verify_agent.sh`: `G-COMPETING-AXIOM-REVISION`; marker
  `V0572-AGENT-ALL-PASS`.

## Recorded results
Initial (all 5 feasible, all proofs ok; independent Python closure oracle match):
- edges: T0 29, T1 50, T2 57, T3 227, T4 65; T1 derives `in(paris,europe)`.
After negative constraints `in(europe,france)`, `in(europe,italy)`,
`in(asia,japan)`, `in(france,france)`:
- feasible = 2 (`T0`,`T1`), `underdet true`, revisions = 3;
  `T2/T3` retracted by negative constraints, `T4` retracted by `france/france`.
After positive constraint `in(paris,europe)`:
- feasible = 1 (`T1`), `underdet false`, revisions = 4;
  `T0` fails positive (`posmiss 1`), `T1` proof graph valid and describes the
  required edge; `T2/T3/T4` remain retracted by negatives.
Fresh process `:load out/axiom_rev_state.l` reproduces final status/eval.
- `AXREV PASS`; full `bash verify_agent.sh` -> `V0572-AGENT-ALL-PASS`
  (`out/verify_agent_0572.txt`).

## Honest limits
- Constraints are experiment-supplied (not external truth labels); the
  experiment shows proof-graph generation, underdetermination recording,
  retraction and revision mechanics over real cached web base facts.
- `T4` is a synthetic unverified candidate proposal proxy; no LLM call is made
  in this deterministic gate.
- Edge-count oracle re-implements the same closure semantics; it validates
  implementation consistency, not truth of the axiom theories.
