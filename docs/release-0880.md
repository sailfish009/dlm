# DLM v0.0880 — hot-index/query layer for typed event-sourced atomstore + synthetic benchmark + DLM parity

Base `dlm_v0.0879`; ledger starts with v0879 255-record prefix; grammar profile 15 files unchanged; reference trees untouched; all v0.0879 modules/events/store frozen; no S1/model answers; no `.safetensors`.

## What was built

- `AtomStoreIndex` over replay of `data/atomstore_events_0879.jsonl` (32 events):
  - validated event hash chain; epoch states 0–3 replayed
  - materialized hot indexes:
    - `by_kind` (Fact/Rule/Conclusion)
    - `by_type` (`Fact:persona/knowledge`, `Rule:token/enable`, `Conclusion`)
    - `by_symbol` (fact keys/values, rule from/to/name/rule_id, conclusion ids/deps, atom ids)
    - `by_entity` (fact sort / rule / derived)
    - `by_status` (latest active/retracted/invalidated)
    - `outgoing` / `incoming` dependency adjacency
    - `epoch_active` active snapshots for epochs 0–3
  - query API: `query(kind/symbol/entity/epoch/active_only)`, `active_at(epoch)`, `invalidated_at(epoch)`, `neighbors(atom_id, direction)`, `index_stats()`
  - validation: compares every index query against naive linear scan over all real atoms/symbols/kinds/entities/epochs/neighbors.
- Synthetic hot-index benchmark:
  - deterministic seed 8800, N=12000 atoms (8000 facts + 3000 rules + 1000 derived conclusions, 11000 events, 11000 dependency links), Q=150 symbol queries
  - results compared to naive linear scan; timings measured.
- DLM parity:
  - for epochs 0–3, active Fact/Rule sets from index are exported as TSV / applied via `:ditoken`/`:dienable`; same 7 probes run; asserted booleans compared with v0.0879 ledger.

## Observed results

### Real atomstore validation
- index validation: **832 / 832 queries matched** naive linear scan; `ok=True`
- structures: `by_kind`, `by_type`, `by_symbol`, `by_entity`, `by_status`, `outgoing`, `incoming`, `epoch_active` = **8 structures**
- v0.0879 parity: active counts `{0:35, 1:33, 2:31, 3:35}` and invalidated lists match; `v0879_match=True`
- sample queries:
  - `symbol=physician, epoch0` → `rule:lex_physician_doctor` (+ relevant symbol hits)
  - `symbol=book_mentions_anglerfish, epoch0` → `fact:book_mentions_anglerfish`
  - `kind=Rule, epoch1` count 12
  - `neighbors(conclusion:physician_question, out)` → `rule:lex_physician_doctor`, `fact:role`

### Synthetic benchmark
| metric | value |
|---|---:|
| N atoms | 12000 |
| Q symbol queries | 150 |
| matched / equal | **150 / 150** |
| build time | 42.668 ms |
| index query total | **33.582 ms** |
| naive linear scan total | **963.459 ms** |
| speedup | ~28.7× |

### DLM integration parity
- 4 epochs × 7 probes = **28 / 28** asserted booleans match v0.0879; active facts/rules loaded from index correctly; rule application counts match 13/12/12/13.

Gate `G-DLM-ATOMSTORE-INDEX-0880`: **22/22 PASS**; ledger **259 records**; ledger SHA `0eaf7e25e0c3aae91e880ecc1943616d4d2fa171cf39d7148b39c75cf7cc035b`; manifest `25ce56aa8078bf23a96c6a2ca63401da75d889565a8d20cfbcf2a9ad7ef61461`.

## Honest scope and limits

- Real atomstore is small (35 atoms, 32 events); index validation is exhaustive over its symbols/queries but not large-scale correctness proof.
- Synthetic benchmark is generated in-memory by deterministic seed; timing is single-run Python wall-clock and subject to machine noise (speedup trend is clear).
- Hot index lives in host tool (`tools/run_atomstore_index_0880.py`), not yet a native Maru runtime store.
- Index metadata/proof integral/Shapley/Möbius fusion remains future work; DLM parity loads active TSV/overlay rules from index.
- No LLM judge/adaptive Turing; deterministic index/benchmark/DLM parity audit.
- Prereg deviation: none.

## Files

- `tools/run_atomstore_index_0880.py`
- `out/atomstore_index_0880_report.txt`, `out/atomstore_index_0880.json`, `out/atomstore_index_0880_manifest.json`, `out/atomstore_index_0880_audit.json`
- prereg: `00-prereg-0880.sh/.out/.sha256`
- root copies: `/research/dlm_atomstore_index_0880_report.txt`, `/research/dlm_atomstore_index_0880.json`, `/research/dlm_dialogue_timeseries_0880.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0880
./verify.sh
# G-DLM-ATOMSTORE-INDEX-0880 PASS
# V0880-AGENT-ALL-PASS
```
