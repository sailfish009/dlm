# DLM v0.0583 — full 509-function structured proof validity (light mode)

Base: `dlm_v0.0582`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Light proof mode
`src/dlm/ir_proof.l` adds a light bookkeeping mode (`*ir-light*`):
- node/edge bookkeeping counts only (`*ir-node-count*`, `*ir-edge-count*`)
  without allocating/concatenating the full graph node/edge string lists;
- all proof obligations still run unchanged: SSA definition/duplicate lookup,
  type checks, CFG/phi predecessor/duplicate checks, call/asm/indirect/intrinsic
  checks, tailcall-ret checks, reachability cache, error diagnostics.

## Full 509 proof measurement
`tools/run_real_ir_subset_full_bench.py` generates the full 509-function
structured fixture `out/maru_real_full.l` and runs `src/agent/ir_real_subset_full_run.l`
inside Maru Lisp:
- extracted functions: **509 / 509** (skipped_parse 0)
- proof completed: **509 ok / 0 fail**
- proof graph bookkeeping (light): **50,627 nodes / 54,132 edges**
- `opt` valid: **509 / 509**, proof-vs-opt mismatch **0**
- elapsed: **135.0s** (including ~25s 2.7MB fixture load), within prereg 240s
- prereg: `00-prereg-0583.sh`, `00-prereg-0583.sha256` (no miss)

The existing 267-function subset gate still exercises full graph
serialization/hash (`nodes 6,589 / edges 6,647 / hash 2731951328`, old 3-function
hash `1467244232` preserved).

## Gates
- new `G-REAL-IR-SUBSET-FULL-PROOF PASS`
- maintained `G-REAL-IR-SUBSET-PROOF`, `G-FULL-IR-OPCODE-GAP` (100%),
  `G-FULL-IR-PER-FUNCTION-REPAIR`, all controls and older gates
- suite marker `V0583-AGENT-ALL-PASS`.

## Honest limits
- Full 509 proof uses light mode: graph node/edge serialization and graph hash
  are not constructed for all 509; those remain measured on the 267-function
  subset. Light mode still counts nodes/edges and runs all obligation checks.
- Full proof wall-clock ~135s; verify suite now includes this cost.
- `:irfullbench` remains Python scale harness via run-program; native Maru Lisp
  port of isolation/repair operators and semantic differential tests remain next.
