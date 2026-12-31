# DLM v0.0868 — DM-IR coverage expansion, unseen-surface generalization, live router, fixed-question paired judge

Base `dlm_v0.0867`; ledger starts with v0867 176-record prefix; grammar profile 15 files unchanged; reference trees untouched; no S1/model answers (`s1_used=false`, `model_loaded=false`); no `.safetensors` in tree.

## Changes from v0.0867

- Expanded optional guide `src/dlm/dialogue_meaning.l` from the 18-probe fragment to generic typed rules/lexicon classes:
  - emotion cause verbs (`laugh`/`smile`) and user statement/recall memory
  - meals (`breakfast`/`lunch`/`dinner`) and breakfast drink slot
  - book title, author, and generic mention argument (`anglerfish`/`submarine`, article skipping)
  - like/dislike/negation and `both` quantifier over lexicon items (`tea`/`coffee`/`jazz`)
  - pronoun ambiguity for `she`/`he`/`they`
- Store `data/dm_store_0868.tsv`: 15 typed persona/knowledge facts.
- Benchmark `data/dm_probes_0868.json`: 33 probes = v0867 regression 18 + unseen-surface held-out 15 (6 sequences).
- Fair flat-retrieval baseline corpus `data/flat_corpus_0868.tsv`: 20 canonical prompt-response pairs for the same store facts (unlike v0.0867's absurd-distractor mechanism corpus).
- Fixed-question paired qwen4-max judge: same 15-turn scripted conversation across three arms (`gtalk_off`, `flat_corpus`, `dm_router`); judge scores each reply on relevance, semantic_fidelity, coherence, human_likeness (1-10); reset state per arm. Judge parse retry completed missing scores (some responses initially returned non-JSON/fenced output; tolerant parser was added and missing turns re-judged).
- Live router trace verifies logic route, DM route, and abstain route.

## Observed results

### Probe arms (deterministic, CPU-only, no S1)

| arm | total correct | regression 18 | heldout 15 | context 10 | clarify/abstain 5 |
|---|---:|---:|---:|---:|---:|
| baseline flat corpus (logic + `:dlpask` + `:gtalk`) | **19/33** | 10/18 | 9/15 | 10/10 | 0/5 |
| proposed DM-IR + answer plan + realization | **33/33** | 18/18 | 15/15 | 10/10 | 5/5 |
| proposed without context/store (ablation) | **29/33** | 16/18 | 13/15 | 6/10 | 5/5 |

- Proposed stage metrics: parse 33/33, plan value 33/33, plan evidence 33/33, faithful realization 33/33.
- Logic regression: **6/6**; live router trace: **3/3** (`logic` -> logic, semantic -> dm, unsupported -> dm abstain).
- Flat corpus passes many positive lexical-overlap probes but fails negation (`not_like_jazz`, `dislike_tea`, `dislike_coffee`), ambiguity/unsupported, and smile-cause paraphrases; it passes 10/10 context checks only because canonical corpus pairs exist and overlap tokens (not because the flat frame tracks context).
- No-context ablation loses context-dependent mention/recall probes (context 6/10), confirming symbolic context state matters.

### Fixed-question paired qwen4-max judge (15 turns, same questions per arm)

| arm | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|
| `gtalk_off` | 3.133 | 2.667 | 3.200 | 4.000 |
| `flat_corpus` | 7.133 | 6.667 | 6.400 | 4.400 |
| `dm_router` | **9.133** | **8.800** | **8.400** | **6.200** |

Paired delta `dm_router - flat_corpus`: relevance **+2.000**, semantic_fidelity **+2.133**, coherence **+2.000**, human_likeness **+1.800**. All 15 turns judged in every arm after retry.

## Honest scope and limits

- Held-out split is an **unseen-surface split within a hand-authored controlled grammar**, not a blind neural generalization test; the grammar/lexicon classes were extended by the experimenter with the new store schema in mind.
- Store facts and responses are small and curated; 33/33 and 9.1/10 relevance measure the controlled semantic fragment, not general open-domain NLU.
- Flat baseline uses canonical prompt-response pairs (a fair lexical-overlap memory test); its failures concentrate in negation/quantifier semantics, ambiguity/abstain, and unseen cause wording. Real v0.0866 OASST retrieval failure was more severe.
- Fixed-question paired judge is a controlled LLM rubric comparison; human_likeness mean 6.2 remains below human-level and no adaptive fresh Turing run was performed in this version.
- Judge scoring has LLM noise; the exact numeric means may shift across reruns; responses and per-turn scores are stored in the ledger/JSON.
- Prereg deviation: none in design; judge JSON parse retry (rejudging 10 turns with tolerant parsing) was performed after the first scoring pass and is disclosed here.

## Files

- `src/dlm/dialogue_meaning.l`, `data/dm_store_0868.tsv`, `data/flat_corpus_0868.tsv`, `data/dm_probes_0868.json`
- `tools/run_typed_generalize_0868.py`
- `out/typed_generalize_0868_report.txt`, `out/typed_generalize_0868.json`, `out/typed_generalize_0868_manifest.json`, `out/typed_generalize_0868_audit.json`
- prereg: `00-prereg-0868.sh/.out/.sha256`
- root copies: `/research/dlm_typed_generalize_0868_report.txt`, `/research/dlm_typed_generalize_0868.json`, `/research/dlm_dialogue_timeseries_0868.jsonl`
- Gate `G-DLM-TYPED-GENERALIZE-0868`: **25/25 PASS**; ledger **185 records**; ledger SHA-256 `b0924585a5435b122c035d59ab91a7990e3db69e2c21a81fef04f4ea10efd8d4`; manifest `78bba20c4d38c0ae79664c86a0f451e9e478ac3f17cf7aa6a48660c90d833963`.

## Reproduce

```bash
cd /research/dlm_v0.0868
./verify.sh
# G-DLM-TYPED-GENERALIZE-0868 PASS
# V0868-AGENT-ALL-PASS
```
