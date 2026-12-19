# dlm 0.0565 — REPL axiom state persistence, noisy dialogue benchmark, schema transfer

Base: dlm_v0.0564 (external Maru v0.0006). Pre-registration:
`00-prereg-0565.sh` (SHA-256 recorded in
`docs/prereg-0565-repl-axiom-state.sha256`), written before the 0565 gate runs.

## Changes
- `src/agent/agent.l`:
  - `*extra-save-hook*` / `*extra-load-reset*` / `*extra-after-load*` hooks
    so the agent core stays independent of the axiom module.
  - `k-save` appends the serialized axiom state; `k-load` resets it before
    loading, then restores admitted axiom rules through the kernel after
    replay.
  - `rule-of-tag` extended with benchmark schemas `B1..B4` (`gp2`, `gp1`,
    `cousin`, `revparent`), preserving existing `G/A1/A2`.
- `src/agent/axiom_dialog.l`:
  - Lisp sexp writer `ax-write-state` serializes `pv-ax-turn`, `pv-axioms`,
    `pv-ax-log`, `pv-ax-sources` into `out` save files.
  - `ax-restore-admitted` re-admits persisted `axiom` entries after load.
  - `ax-meta-line` adds `:axiom verdict TAG` (DLM kernel verdict party) and
    `ax-bench-rows` for compact status extraction.
- Test drivers: `axiom_persist_a.l`, `axiom_persist_b.l`,
  `axiom_legacy_check.l`, `axiom_transfer.l`, `axiom_bench_run.l`.
- `tools/run_axiom_repl_bench.py`: runs each held-out episode as a fresh Maru
  process through the real `(dlm 'repl)` stdin loop, parses status rows, and
  scores against held-out gold.
- `verify_agent.sh`: adds `G-AXIOM-PERSIST`, `G-AXIOM-TRANSFER`,
  `G-AXIOM-BENCH`; final marker `V0565-AGENT-ALL-PASS`.

## Recorded results
- `G-AXIOM-PERSIST PASS`: session A save -> fresh process B load restores
  G summary `axiom axiom web 1 llm 0 human 1 reject 0 admitted true`, A2
  rejected, log/turn 5, sources restored, `holds grandparent(a,c) true`;
  legacy save without axiom lines loads as `(0 0 0 ())`.
- `G-AXIOM-TRANSFER PASS`: alpha-renamed rule has same `bc-schema-key`
  3277428280; persisted summary reports key/class `axiom`; basis cell state
  `(1 2 2 1)` (state active, visits 2, accepts 2, meta len 1); log 5.
- `G-AXIOM-BENCH PASS`: 4 held-out noisy REPL episodes.
  - aligned: TP3 FP1 FN1 TN3, P=0.750 R=0.750 F1=0.750.
  - shuffled human-label control: TP1 FP3 FN3 TN1, P=0.250 R=0.250 F1=0.250.
  - All episode processes rc=0; result JSON: `out/axiom_bench.json`.
- Full `bash verify_agent.sh` -> `V0565-AGENT-ALL-PASS`
  (`out/verify_agent_0565.txt`).

## Honest limits
- The 4-episode benchmark is a deterministic integration fixture demonstrating
  the held-out scoring and shuffled-control separation; it is small and not a
  statistical generalization claim.
- Transfer is content-key identity plus persisted status/cell lookup on an
  alpha-renamed rule, not a new inductive transfer experiment.
- `:axiom verdict` was added to expose the existing `ax-dlm-verdict` function
  to the REPL; the benchmark exercises it through stdin.
