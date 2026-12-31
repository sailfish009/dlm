# DLM v0.0869 — blind held-out + OOD generalization and abstention evaluation (frozen v0.0868 DM-IR/store)

Base `dlm_v0.0868`; ledger starts with v0868 185-record prefix; grammar profile 15 files unchanged; reference trees untouched; **`dialogue_meaning.l` and `dm_store_0868.tsv` frozen unchanged from v0.0868**; no S1/model answers; no `.safetensors`.

## What was measured

- Before any DLM response was generated, external qwen4-max paraphrased 42 pre-registered seed specs into `data/blind_set_0869.json` (hash `d69aad9b...7430c`, manifest `data/blind_set_0869_manifest.json`, raw log `out/blind_generation_0869_raw.txt`):
  - covered single 20: emotion cause (laugh/smile), meal/drink, book title/author/mention, role, like/dislike/both/not-like
  - covered context 4 sequences x 2 turns = 8: book title -> pronoun mention; user emotion statement -> recall
  - ambiguous 4: she/he/they doctor and who-is-she
  - OOD/unanswerable 10: missing lunch/dinner-drink, unknown book/fact, robot, classical music, anger, residence, Mars population
- Exact duplicates against the 33 v0.0868 regression probe strings: 0.
- Arms on the exact frozen blind set: `dm_router` (logic + `:dmanswer`, no raw corpus response) and `flat_corpus` (canonical flat corpus retrieval baseline). No LLM judge or adaptive Turing in this version.
- Gate `G-DLM-BLIND-GENERALIZE-0869`: **20/20 PASS**; ledger **190 records**; ledger SHA `8c7ca60839a5bf7f6fe07abd9b9f1e0431d35bec359066d20b781d3fe57d2ea1`; manifest `0bf1b617607b11f762d97ee664bc4e2db1dea5cd43358150c546ef683509cd45`.

## Observed results

| metric | dm_router | flat_corpus |
|---|---:|---:|
| total correct / 42 | **30/42** | 15/42 |
| covered single 20 | **14/20** | 10/20 |
| covered context 8 | **3/8** | 5/8 |
| covered total 28 | **17/28 (60.7%)** | 15/28 |
| ambiguous clarify 4 | **4/4** | 0/4 |
| OOD abstain 10 | **9/10** | 0/10 |
| OOD store-fact hallucination | **1** | 10 |
| parse / plan value / evidence / faithful | 31 / 30 / 32 / 40 | - |

- v0.0868 regression was 33/33; frozen module drops to **17/28 covered** on blind paraphrases (generalization gap ~39 pp).
- Flat corpus remains worse overall (15/42), with 0/4 clarifications and 0/10 OOD abstentions (all 10 OOD treated as answerable/hallucinated).
- Logic regression: **6/6**.

## Blind failure taxonomy (frozen v0.0868)

1. **Lexical synonym gap**: `physician` (vs doctor), `fond of` / `enjoy` (vs like), `isn''t really to your taste` (vs not like) -> abstain.
2. **Morphology/plural gap**: `submarines` not matched by frozen mention parser -> abstain.
3. **Syntactic form outside surface patterns**:
   - `I smiled when ...` (inflected `smiled`, no `made me`) not parsed as statement.
   - `I laughed because ...` not parsed as statement; frozen statement branch returns empty response when `pred=none` (bug surfaced).
   - `What did I mention a moment ago that made me laugh?` hits mention/book path and asks about a book instead of recall; `What was it I mentioned before that put a smile on my face?` returns the assistant's smile fact instead of user memory.
4. **Overgeneralized false-positive OOD**: `Who is the author of a book on quantum gravity?` -> `Mira Chen` (stored book author) because the frozen parser ignores the book qualifier/entity grounding; 1/10 OOD hallucination.
5. **Working pieces**: pronoun ambiguity 4/4 clarifications (including paraphrased she/he/they questions), 9/10 OOD abstentions, many single-turn paraphrases (emotion cause, meals/drink, book title/author/mentions, like/both) still parsed via generic typed rules.

## Honest scope and limits

- Blind set is an LLM surface paraphrase of frozen seed specs; gold labels come from the frozen schema/store, but generated phrasing can be awkward or semantically drift slightly (all 42 questions and raw LLM output are saved for audit).
- No grammar/store tuning occurred after generation; these blind failures are genuine coverage/grounding gaps of frozen v0.0868.
- No fresh adaptive Turing or LLM judge in v0.0869; this is a deterministic stagewise blind evaluation.
- The empty-response statement bug is a frozen implementation defect exposed by the blind set; it is left unfixed in v0.0869 to keep the evaluation frozen and will be fixed in the next version.
- Prereg deviation: none.

## Files

- `data/blind_set_0869.json`, `data/blind_set_0869_manifest.json`, `out/blind_generation_0869_raw.txt`
- `tools/generate_blind_0869.py`, `tools/run_blind_generalize_0869.py`
- `out/blind_generalize_0869_report.txt`, `out/blind_generalize_0869.json`, `out/blind_generalize_0869_manifest.json`, `out/blind_generalize_0869_audit.json`
- prereg: `00-prereg-0869.sh/.out/.sha256`
- root copies: `/research/dlm_blind_generalize_0869_report.txt`, `/research/dlm_blind_generalize_0869.json`, `/research/dlm_dialogue_timeseries_0869.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0869
./verify.sh
# G-DLM-BLIND-GENERALIZE-0869 PASS
# V0869-AGENT-ALL-PASS
```
