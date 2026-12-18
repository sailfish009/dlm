# dlm 0.0558 — DLM deductive learning on Maru v0.0002 packed cells

## Change
- Default external Maru dependency is now `MARU_ROOT=/research/maru_v0.0002`
  (`tools/maru_env.sh`, `tools/maru_runtime.py`). DLM `channel.lst` appends
  `src/dlm/packed_search.l`; the effective channel is Maru v0.0002
  (`boot`, `arc`, `conversion`, `arena`, `sparse`, `nondet`, `checkpoint`, `dectree`) plus DLM.
- `src/dlm/packed_search.l`:
  - `DLM-PCELL` schema `((w q16) (visits i32) (hits i32) (flag i32))` (16 bytes/cell) on the
    Maru v0.0002 opaque packed grid; `pcell-make w h d expected-active` creates the grid,
    bitset and integer hash.
  - `pcell-activate!` records active cells in the packed `flag` field, bitset and open-address
    hash; `pcell-active-cells` enumerates active cells via `bitset-first/next` (not a full
    300k scan); `pcell-lookup` is O(1) expected.
  - `pcell-verdict!` / `pcell-train-verdict!` update Q16 weight, visits, hits using only the
    DLM kernel verdict tag; `pcell-accepted?` dispatches `accept/reject/exhausted/invalid`
    through Maru v0.0002 balanced decision tree `match-dt`.
  - `pcell-trail-w-set!` integrates Undo Trail (`trail-grid-set!`) for transactional tentative
    weight updates; `pcell-save/load` wraps `packed-grid-save/load` and rebuilds the active
    bitset/hash from persisted `flag` fields via the native `packed-grid-collect-active!`
    primitive; dimension/schema/checksum validation is inherited.
- New fixture `src/agent/test_packed_grid.l` + DLM gate `G-PACKED-CELLS`.

## Measured results (G-PACKED-CELLS on `/research/maru_v0.0002`)
- Large 3D cell arena: `100 x 100 x 30 = 300,000` cells at stride 16 = **4.8 MB** single opaque
  arena, zeroed and GC-opaque; **84 sparse active cells** map the DLM 84-cell rule-template
  family (4 heads x 7 shapes x 3 body predicates): active count 84, hash lookup hit for `(0,0,0)`
  and miss for inactive `(99,99,29)`.
- Kernel-verdict-only Q16 training over 12 tasks (chain/star/revstar) produced target-cell
  weights `-262144` (-4.0 in Q16), visits 12, hits 4, non-target weight `-786432` (-12.0).
- Held-out attempt totals on 6 tasks:
  - **learned weights + best-first lazy search: 12** (chain/star/revstar = 2/6/4),
  - static order: **192** (2/80/110),
  - deterministic random controls (3 seeds): **204 / 254 / 108** (mean 188.7).
  Learned reduces search attempts by 93.75% vs static and is much below every random seed.
  The existing small-grid list baseline `G-GRID` still passes (84 cells; static 192, random
  204/254/108, learned list-order 14); the new packed path improves to 12 via best-first ties.
- Atomic binary checkpoint: file size **4,800,080 bytes** (80-byte header + 4,800,000 payload);
  `.tmp` absent after rename; load restores 84 active cells, weights, visits, hits and the same
  held-out learned total (12); loading with wrong dims returns `(error dims-mismatch 100 100 30)`.
- Undo Trail: failing `with-branch` tentative weight update leaves weight unchanged (65536) and
  trail depth 0; successful branch commits weight 196608 with trail depth 1.
- `match-dt` verdict dispatch keeps the same weights/held-out totals.
- Observed runtime for `test_packed_grid.l` (9 kernel-training/held-out families + 4.8 MB
  checkpoint save/load + trail, channel load included): ~65 s wall time on the reference machine;
  this is dominated by DLM kernel verdict computation (1,008 kernel calls), not packed I/O.

## Verification (measured)
- `bash verify_agent.sh` -> `V0558-AGENT-ALL-PASS` (62 DLM gates including `G-PACKED-CELLS`).
- `bash verify_all.sh` -> `V0558-ALL-SUITES-PASS` (agent, offline `verify.sh`, TLS, lang,
  secrets, external Maru check at `/research/maru_v0.0002`).
- `bash verify_net.sh` (external network) -> `V0558-NET/BASIS/KERNEL PASS` (run separately).

## Limits / scope
- Existing DLM spatial/list gates (`spatial.l`, `test_grid.l`, `test_weights.l`) remain as
  small-grid controls and compatibility paths; this release adds the packed large-cell path
  rather than rewriting every DLM module to packed storage.
- Packed PCELL stores weights/visits/hits/flag; rule semantics remain in `ax-rule`/kernel.
- `verify_all.sh` still requires external Maru v0.0002 at `MARU_ROOT` (or explicit override).
