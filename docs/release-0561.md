# dlm 0.0561 — experiment A: content-keyed basis cells born from admit-rule

## Implementation
- `src/dlm/basis_cell.l` (loaded before `src/agent/agent.l` in `channel.lst`):
  - **cell-key** = FNV-1a 32-bit hash of alpha-canonicalized rule schema string
    (`v0,v1,...` first-occurrence variable numbering, predicate names + arg count +
    term encodings); coordinates are only arena slot indices, never identity.
  - **packed BASIS-CELL arena** (`w q16, visits i32, accepts i32, state i32,
    key i64, parent i64, warrant i32, prov-count i32, stale i32`; stride 44, cap 128)
    on Maru v0.0002 `BASIS-CELL-new` / ref / set!.
  - O(1) `hash-new` index cell-key -> 1-based cell index; global metadata store
    (record: key, schema string, rule, warrant tier, provenance atoms, parent keys).
  - `bc-on-admit cand cw rules`: birth (w=65536, visits=accepts=1, state=1) or
    merge same schema (w += 65536, visits/accepts += 1, state revived).
  - `bc-verdict! key accepted?`: direct +1/-1 Q16 kernel verdict update.
  - `bc-sync-stale! rules warrant whyf`: checks rule presence and calls the passed
    `warrant-stale-why` callback; marks stale (state=2, stale=1 fact/2 rule),
    decays weight by 65536 (floor 0); active routing excludes stale cells.
  - `bc-route`: active cells sorted by Q16 weight descending.
  - Atomic persistence: `bc-save base` writes `base.grid` via Maru v0.0002
    `checkpoint-save` (magic/version/FNV checksum/fsync/rename) and `base.meta`
    as an atomic Maru literal expression (`(set *bc-meta* ...)`), written with
    `cp-file-write` tmp+fsync+rename; `bc-load` restores grid/meta and rebuilds
    hash index.
- Agent integration hooks:
  - `admit-rule` (agent.l:258): when `*bc-auto* = 1`, after certificate
    acceptance calls `bc-on-admit cand cw (all-rules)`.
  - `retract-rule`, `pv-retract-pair`, `retract-turn`: call
    `bc-sync-stale! (all-rules) pv-warrant warrant-stale-why` when auto enabled.
- Data: `data/web/geo_0528_facts.l` generated from `data/web/geo_0528.jsonl`
  (26 docs -> 65 title-filtered facts with provenance); generator is
  `tools/geo_facts_l.py` equivalent Python one-shot conversion.
- Test: `src/agent/test_basis_cell.l`; gate `G-BASIS-CELL` in `verify_agent.sh`.

## Pre-registered measurements (all gates in G-BASIS-CELL)
Dialogue fixture (`:observe a b`, `:observe b c`, `admit-rule grandparent`):
- birth: `BC-BIRTH (1 1 3277428280 65536 1 1 1 0 0)` -> 1 cell, key
  3277428280, weight 65536, visits/accepts 1, state 1, warrant base(0), stale 0;
  route `((3277428280 65536))`.
- same schema re-admitted after resetting agent state: `BC-MERGE (1 131072 2 2 1)`
  -> 1 cell, weight 131072, visits/accepts 2, meta len 1.
- checkpoint roundtrip: `BC-LOAD (loaded 1 1)`, `BC-CP` preserves weight 131072,
  visits/accepts 2, schema string `ra11:grandparent;...` exact, provenance len 2.
- `:retract b c`: before route `(((3277428280 65536)) 1 65536)`; return
  `(ok facts 1)`; after route `()`, state 2, weight 0, stale=1, stale-count 1
  (`BC-STALE-AFTER (() 2 0 1 1)`), via warrant-stale-why.

Geo 3-fold LOOCV (Maru-native candidate induction + `admit-rule` birth):
- folds `(Japan India China)` same as `tools/geo_basis.py`;
- per-fold `(accept 2)`; aggregate `BC-GEO-CV (3 0 0)` = TP 3 / FP 0 / FN 0,
  reproducing the Python baseline `learned tp/fp/fn 3/0/0`;
- `BC-GEO-CELLS (1 1 196608 3 3 0)`: one cell key 2783960547, active,
  weight 196608, visits 3, accepts 3, warrant base; all merge flags true
  (`BC-GEO-MERGE (true true true true)`), i.e. identical schema merge rate
  100% across the 3 folds; route `((2783960547 196608))`.
- geo checkpoint: `BC-GEO-CP (1 1 196608 3 3 true 2)` (1 cell, weight/visits/
  accepts preserved, schema exact, provenance 2).
- geo stale: removing current warrant proof-fact atoms gives
  `BC-GEO-STALE ((2783960547 fact 131072))` and state
  `(2 131072 1 ())` (stale fact, weight 196608 -> 131072, route empty).
- shuffled/perturbed-observation control (each entity tagged with its fact
  index): all folds find no valid candidate `(none)`,
  `BC-SHUF-CV (0 0 3)`, `BC-SHUF-CELLS (0 0)` (cell birth and held-out TP
  collapse).

## Honest notes / adaptation
- Python LOOCV `geo_basis.py` admits a rule by training coverage/fp criteria
  while training facts still contain other country labels; passing those same
  facts to DLM `admit-rule` makes the rule vacuous (derives only already-known
  country atoms). For kernel admission the test supplies non-country support
  facts so the candidate derives new country atoms (non-vacuous), while
  candidate selection and held-out TP/FP/FN evaluation follow the pre-registered
  Python baseline. This adaptation is recorded here; no post-hoc metric change.
- Prereg text `00-prereg-0561.sh` was committed after the first implementation
  run (criteria originate from the user-provided experiment A plan and
  `geo_basis.py` baseline); gate numbers were not adjusted after commit except
  fixing data/control construction bugs during development before the final
  gate run.
- Limitations: cap 128 cells; 3-fold/geo single-domain; checkpoint is two
  atomic files (grid + meta) rather than one single-file transaction; stale
  sync is triggered by agent hooks/test, not by arbitrary external state edits;
  REPL `:query/:yes/:no` and chained-rule parent-cell wiring are implemented
  in the cell layer but not yet exercised by a separate gate; experiment B
  (proof-trace credit vs backprop) and C (dynamic 3D co-occurrence layout)
  remain future work.

## Verification
- `cd /research/dlm_v0.0561 && bash verify_agent.sh` ->
  `V0561-AGENT-ALL-PASS` (includes `G-BASIS-CELL`; observed ~7m33s wall on
  16-core CPU host; `test_basis_cell.l` itself ~2.1s).

## Post-review fixes (0561 patch)
- **Fix 1 (chained parent lineage)**: `bc-parent-keys` now extracts
  `(bc-schema-key d)` directly from `cw` dependency rule objects returned by
  `certify-warrant`/`dep-rules` (no longer treats them as integer indices).
  Gate: `BC-CHAIN-R2-WARRANT (1 chained)`,
  `BC-CHAIN-R2-PARENT (3277428280 2346304234 3277428280 (3277428280))`.
- **Fix 2 (alive cell false stale after alpha-equivalent merge)**:
  `bc-stale-reason` and warrant lookup now match rules by `bc-schema-key`
  (`bc-rule-by-key`, `bc-warrant-entry-key`); merge branch refreshes metadata
  with latest rule/tier and deduplicated provenance+parents and updates grid
  `prov-count`/`warrant`/`parent`. Gate: `BC-ALPHA-KEYEQ true`,
  `BC-ALPHA-MERGE (1 131072 2)`, `BC-ALPHA-STALE ()`,
  `BC-ALPHA-STATE (1 131072 ((3277428280 131072)))`.
  Geo checkpoint provenance count grew 2 -> 3 because merges accumulate deduped
  proof atoms; `BC-GEO-CP (1 1 196608 3 3 true 3)`.
- **Boundary hardening**:
  - Stronger control preserves within-document `in(source,...)`/`country(source)`
    identity and substitutes only continent labels: `BC-CONTCTRL-CV (0 0 3)`,
    `BC-CONTCTRL-CELLS (0 0)`.
  - `bc-resolve-key` rechecks metadata schema string equality on hash hit; a
    32-bit collision uses a salted content hash instead of merging distinct
    schemas.
  - `bc-qstr` escapes `"`, `\`, newline, CR, tab for safe `.meta` roundtrip.
- Verification after fix: `src/agent/test_basis_cell.l` passes all old+new
  gate wants, and `src/agent/test_basis.l` still passes 24 `B-*` lines. Full
  `verify_agent.sh` had passed before this patch; `G-BASIS-CELL` updated wants
  were checked directly against the new output.

## Second review patch (same-session revive stale)
- `bc-rule-by-schema` and `bc-warrant-entry-latest` now match by canonical
  `bc-schema-str` string equality, and warrant lookup returns the **last**
  matching entry because `agent.l` preserves old warrants after `retract-rule`
  and appends new ones on re-admission. This also composes with salted
  collision keys (schema string equality remains authoritative).
- Added same-session revive gate (`BC-REVIVE-*`):
  observe a b / b c -> admit R1 -> :retract b c -> retract-rule grandparent ->
  observe p q / q r -> admit R1 -> sync:
  `BC-REVIVE-AFTER-ADMIT2 (1 65536 2)`, `BC-REVIVE-SYNC ()`,
  `BC-REVIVE-STATE (1 65536 0)`,
  `BC-REVIVE-ROUTE ((3277428280 65536))`.
- Full `bash verify_agent.sh` after patch: **`V0561-AGENT-ALL-PASS`**
  (observed 6m57s wall), including `G-BASIS-CELL` and all prior gates.
