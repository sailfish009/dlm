# dlm_v0.0890 — restore DM router + rotating realization in native Maru (`:rtalk`), fixed-script paired judge reproduction

## Scope
- Base: `dlm_v0.0889` frozen; untouched source/Lean/data files hashed against base. Only `channel_guide.lst` (adds eventstore after atoms, router_dialogue last) and new `src/dlm/router_dialogue.l` changed in DLM.
- Shell harness `tools/paired_0890.sh` (bash/coproc/curl/jq, no Python); gate `G-DLM-DM-ROUTER-RESTORE-0890` PASS, suite `V0890-DLM-DM-ROUTER-RESTORE-ALL-PASS`; all **50 checks PASS**.
- Fixed 12-turn script from frozen `data/open_script_0872.json`; qwen4-max rubric: relevance/semantic_fidelity/coherence 0-10, human_likeness 1-10; 13 cumulative overlay rules loaded; DM store `dm_store_0868.tsv`; `drset rotating`.

## Native router
- `router_dialogue.l`: `:rtmode dm|hybrid`, `:rtalk <prompt>`.
  - dm mode: `dr-answer` (DM router + rotating realization), no fallback.
  - hybrid mode: fallback to baseline `nc-talk` only when `STATUS=abstain` and `FOCUS` in `unsupported`/`empty_response` (matches v0.0872/0873 route semantics).
- Fresh native Maru agent per arm; init/overlay identical; twelve turns.

## Observed results (final verify run)
| arm | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|
| `dm_router_rotating` | **5.917** | **6.167** | **6.250** | 3.000 |
| `dm_plus_gtalk_rotating` (hybrid) | 3.417 | 2.917 | 3.250 | 3.417 |
- Historical v0.0873 rotating reference: 5.667 / 5.750 / 6.333 / 3.250 (`/research/dlm_v0.0873/docs/release-0873.md`).
- Historical v0.0872 `dm_plus_gtalk`: 3.167 / 2.917 / 3.167 / 3.167 (`/research/dlm_v0.0872/docs/release-0872.md`).
- DM arm reproduces v0.0873 rotating range within judge noise; coherence 6.25 vs v0.0889 strict-state coherence 3. Hybrid matches v0.0872 dm_plus_gtalk; 12/12 scored in both arms, no null scores; dm routes all 12 turns; hybrid fallback count >=1; covered answers `The Hidden Ocean` and submarine answer present.

## Diagnosis confirmed
- Earlier pre-Lean gap came from **routing**, not Lean: v0.0889 Turing harness used only `:gtalk` (strict/state wrapper) and bypassed DM router + rotating realization. Restoring the native router recovers coherence (~3 -> 6.25) and human likeness (~2 -> 3.0) on the same fixed script, matching v0.0873.

## Accounting / limits
- Initial paired harness mean computation was broken (awk JSON parse -> 0) and one hybrid turn scored null due judge JSON parse; fixed means to jq aggregation and added 5-attempt judge retry, then full verification reran clean 12/12 both arms. Disclosed deviation: prereg written after exploratory dm/hybrid runs; final gate uses revised script and full fresh run.
- This is controlled fixed-script rubric scoring, not adaptive blind Turing; scores fluctuate with judge; gate certifies router restoration and reproduction of historical range, not human Turing pass. Lean/eventstore certificates remain separate internal verification features.
