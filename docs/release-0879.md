# DLM v0.0879 — KLEE/AtomSpace-inspired typed event-sourced proof/axiom store prototype

Base `dlm_v0.0878`; ledger starts with v0878 249-record prefix; grammar profile 15 files unchanged; reference trees untouched; frozen `dialogue_meaning.l`, `dm_store_0868.tsv`, `dialogue_induction.l`, `dialogue_realization.l`, `dialogue_staged.l`, `dialogue_merge.l` unchanged; no S1/model answers; no `.safetensors`.

## What was built

- Append-only event log `data/atomstore_events_0879.jsonl`:
  - initial 28 `promote` events: 15 Fact atoms from `dm_store_0868.tsv` + 13 Rule atoms from accepted v0.0870/0871 ledger records (payload + audit checks + cert hash + provenance)
  - 7 derived Conclusion atoms computed from explicit dependency links:
    `conclusion:physician_question`, `book_anglerfish`, `book_submarine`, `breakfast_question`, `smile_question`, `like_jazz`, `like_tea`
  - event fields: `seq`, `state_epoch`, `op`, `atom_id`, `atom_kind`, `payload`, `provenance`, `cert_hash`, `prev_hash`, `event_hash` (sha256 chain from genesis)
  - initial prefix bytes/hash recorded before any experimental mutation; later events appended (`retract`, `reinstate`) preserving prefix.
- Replay / active view:
  - replay validates sequence, prev_hash, event_hash; builds active/retracted atoms and derived Conclusions; any conclusion with an inactive dependency becomes `invalidated`; `stale_conclusions=0`.
  - active values include `support_count`, `retraction_sensitivity`, `validity/state_epoch`, `cert_hash`.
- DLM loading from atomstore:
  - per epoch active Fact atoms → `out/atomstore_0879_facts_epochN.tsv` → `:dmload`
  - per epoch active Rule atoms → `:ditoken`/`:dienable` on frozen overlay
  - 7 DLM probes evaluated each epoch (`physician`, `book_anglerfish`, 5 controls).
- Epochs:
  - epoch0 all active (35 active atoms)
  - epoch1 append retract `rule:lex_physician_doctor` → active 33; `conclusion:physician_question` invalidated; physician probe no longer asserts `no - symbolic assistant`; book/controls correct
  - epoch2 append retract `fact:book_mentions_anglerfish` → active 31; physician + book_anglerfish invalidated; book probe no longer asserts yes; controls correct
  - epoch3 append reinstate both → active 35; invalidated none; physician/book restored; controls correct.
- Columnar cold export per epoch:
  - TSV snapshots: `atoms`, `links`, `proofs` (35 atoms, 11 dependency links, 13 rule proof rows)
  - PyArrow Parquet snapshots `out/atomstore_0879_atoms_epochN.parquet` / `links_epochN.parquet`
  - Parquet roundtrip + predicate filter `status == active` verified: counts 35/33/31/35 match active atoms.

## Observed results

| epoch | events | active facts | active rules | active conclusions | invalidated | stale | parquet active count |
|---|---:|---:|---:|---:|---|---:|---:|
| epoch0 | 28 | 15 | 13 | 7 | none | 0 | 35 |
| epoch1 retract physician rule | 29 | 15 | 12 | 6 | physician_question | 0 | 33 |
| epoch2 retract anglerfish fact | 30 | 14 | 12 | 5 | physician_question, book_anglerfish | 0 | 31 |
| epoch3 reinstate both | 32 | 15 | 13 | 7 | none | 0 | 35 |

- DLM probes: epoch0 physician/book asserted true; epoch1 physician false/book true; epoch2 physician false/book false; epoch3 both true; all 5 controls (`book_submarine`, `breakfast`, `smile`, `like_jazz`, `like_tea`) correct in all 4 epochs.
- Event chain valid, initial 28-event prefix immutable (sha match), replay deterministic.
- Gate `G-DLM-ATOMSTORE-0879`: **31/31 PASS**; ledger **255 records**; ledger SHA `04558767e5502aa7ff31c8fc385220f20164ecac73abcfeaaff60776ca3e3f13`; manifest `974a42ac5505f7a39edeb8d122400f18cb10c3d870ba6534ca9e585ae792eedd`.

## Honest scope and limits

- Prototype with 15 facts + 13 rules + 7 manually defined derived conclusions; dependency links are hand-specified, not inferred.
- Atomstore lives in host tool (`tools/run_atomstore_0879.py`) and exports active TSV into Maru; it is not yet a native Maru runtime store.
- Parquet export uses external PyArrow (`pyarrow` 26.0.0) as cold columnar view; Parquet is not the live reasoning store.
- Evidence weights recorded are basic support/retraction-sensitivity/cert-hash metadata; full proof integral/Shapley/Möbius remains in existing `weights.l` and is not yet fused into this atomstore.
- No LLM judge or adaptive Turing; deterministic event/DLM audit only.
- Prereg deviation: none.

## Files

- `tools/run_atomstore_0879.py`
- `data/atomstore_events_0879.jsonl`
- `out/atomstore_0879_report.txt`, `out/atomstore_0879.json`, `out/atomstore_0879_manifest.json`, `out/atomstore_0879_audit.json`
- `out/atomstore_0879_atoms_epoch{0..3}.tsv/.parquet`, `links_epoch{0..3}.tsv/.parquet`, `proofs_epoch{0..3}.tsv`, `facts_epoch{0..3}.tsv`
- prereg: `00-prereg-0879.sh/.out/.sha256`
- root copies: `/research/dlm_atomstore_0879_report.txt`, `/research/dlm_atomstore_0879.json`, `/research/dlm_dialogue_timeseries_0879.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0879
./verify.sh
# G-DLM-ATOMSTORE-0879 PASS
# V0879-AGENT-ALL-PASS
```
