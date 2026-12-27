# DLM v0.0847 — independent replication of the dialogue transfer experiment with fixed libraries and controls

Base `dlm_v0.0846` untouched; no grammar changes; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors` in tree.

## Why redo v0.0846

v0.0846 compared an empty-library control against a "old library" round that **mutated the library mid-round** (each accepted renamed rule was appended, so later tasks saw a growing 11→21 library). That confounded the claim "old verified-rule library hurts S1". v0.0847 freezes the library per condition, repeats the empty condition for determinism, and adds a dummy-library control.

## Fixed-library replication results (same 12 renamed tasks, identical option SHA)

| condition | prompt library | first-attempt correct | recovered | final sound | mean checks | entries / chars |
|---|---|---:|---:|---:|---:|---:|
| `rep_A_empty_1` | empty | **8/12** | 4 | 12/12 | **1.417** | 0 / 0 |
| `rep_B_old_fixed_1` | fixed old original rules | **5/12** | 7 | 12/12 | **1.750** | 11 / 645 |
| `rep_C_old_plus_renamed_fixed_1` | fixed old + renamed rules | **4/12** | 8 | 12/12 | **2.167** | 21 / 1115 |
| `rep_D_dummy_fixed_1` | fixed dummy unrelated rules | **2/12** | 10 | 12/12 | **2.250** | 11 / 718 |
| `rep_A_empty_2` | empty repeat | **8/12** | 4 | 12/12 | **1.417** | 0 / 0 |

- Empty condition is deterministic across repeats: identical 8/12, 1.417, identical per-task choices (`A1 == A2`).
- Fixed old library still lowers first-attempt vs empty (8→5) and raises mean checks (1.417→1.75), so a **context-interference effect exists**; however it is weaker than v0.0846's 8→2.
- Dummy unrelated library hurts even more (8→2, mean checks 2.25). Therefore the effect is **not specific to old verified rule semantics**; generic library-like prompt context/format/length interferes with S1 option ranking. My earlier phrasing "old library causes negative transfer" was too strong; v0.0846 was partly confounded by mid-round library growth.
- C condition includes all renamed correct rules in fixed library yet stays at 4/12; this strengthens the diagnosis that prompt format/context interference dominates over content.
- All conditions keep final sound 12/12 via DLM kernel counterexample feedback.
- Ledger: data/dialogue_timeseries_0847.jsonl = v0.0846 27-record prefix + 5 replication records = 32 records.

## Gate `G-DLM-DIALOGUE-TRANSFER-REPLICATION-0847`: 11/11 PASS

Checks: ledger prefix matches v0.0846; seq strict; 5 replication runs; final sound 12 every run; A1/A2 exact determinism; option SHA present; dummy control; manifest hashes; no weights; base grammar unchanged. Suite `V0847-AGENT-ALL-PASS`. Ledger SHA-256 `9c223cdabcafeeeeb3be27158740dab4e77519181e3e323e3aaa4e338d4a820f`; manifest `2829ac114d4a684cad028da691e918731ed9c2ae6127e1bb3894edad0b40ce5b`.

## Revised interpretation

- Keep only the robust claim: under this prompt format, injecting a multi-rule library **degrades S1 first-attempt ranking**, and the degradation is not specific to the old verified rules (dummy library is worse).
- Retract the specific v0.0846 attribution of 8/12→2/12 to old-rule negative transfer: with fixed library, old is 5/12; the stronger drop came from the growing-library confound.
- v0.0845 round1→2 gain remains non-isolated/unclear; do not claim dialogue-memory improvement without fixed-library and format/length controls.
- Next experiment: test compact structural library formats and prompt-length-matched variants; isolate tokenization/context-length effects before reasoning about transfer semantics.
