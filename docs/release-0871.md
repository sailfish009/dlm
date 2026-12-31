# DLM v0.0871 — inductive round 2: contraction negation, taste-like, mentioned-recall proposals on cumulative v0.0870 overlay

Base `dlm_v0.0870`; ledger starts with v0870 204-record prefix; grammar profile 15 files unchanged; reference trees untouched; **`src/dlm/dialogue_meaning.l` and `data/dm_store_0868.tsv` frozen unchanged from v0.0868**; no S1/model answers; no `.safetensors`.

## What was built

- Extended optional overlay `src/dlm/dialogue_induction.l` with native `contraction_neg` normalization (`isn/aren/wasn/weren/doesn/didn/don/hasn/haven/couldn/wouldn/shouldn -> not`).
- Cumulative accepted rule set loaded from v0.0870 ledger: 10 accepted rules active before round-2 proposals.
- Round-2 candidates from v0.0870 residual blind failures:
  - accepted 3: `grammar_contraction_neg`, `lex_taste_like` (`taste->like`), `morph_mentioned_say` (`mentioned->say`)
  - rejected 1: `bad_lex_taste_doctor` (`taste->doctor`) — `target_failed:t_bad_taste`; **unsound_accepted=0**
- Per-candidate audit reset runtime/store/overlay (cumulative accepted + candidate) and checked: candidate target tests, v0.0868 regression 33, ambiguous 4, existing OOD 9.
- New fresh controlled holdout `data/holdout_round2_0871.json` (12 probes: contractions, taste phrase, plural mention, qualifier guard, empty-response guard, statement/recall context).

## Observed results (deterministic, CPU-only, no S1)

| evaluation | result |
|---|---:|
| baseline rules (v0.0870 accepted) | 10 |
| new accepted / proposed | **3 / 4** |
| rejected unsound candidate | **1** (`unsound_accepted=0`) |
| regression v0.0868 33 | **33/33** |
| holdout round1 12 | **12/12** |
| holdout round2 12 | **12/12** |
| v0.0869 frozen blind 42 | **38/42** (was 36/42 at v0.0870, 30/42 at v0.0869) |
| blind covered single | **20/20** (was 18/20) |
| blind covered context | 4/8 |
| blind ambiguous clarify | 4/4 |
| blind OOD abstain | **10/10** |
| blind parse/value/evidence/faithful | 42 / 38 / 42 / 42 |
| logic regression | **6/6** |

- Gate `G-DLM-INDUCTIVE-ROUND2-0871`: **21/21 PASS**; ledger **211 records**; ledger SHA `34a50b654b905596760bb84c95d2f03b0f5dcc42ab069ed91d965f0b73e7540a`; manifest `5f55a3da40e7323dcd5412695e7330fbca7bf2c0706fce68dc8520ea2f205905`.

## Residual blind failures (4/42, all context gold wording drift)

`ctxC_t1`, `ctxC_t2`, `ctxD_t1`, `ctxD_t2`: the cumulative overlay now parses the statements and recalls correctly (`ok` status, `user_smile_cause`/`recall_user_smile`/`user_laugh_cause`/`recall_user_laugh`), but the frozen v0.0869 blind gold strings contain LLM paraphrase wording (`your friend singing a song...` vs generated surface `your friend sang a song...`; `your neighbor playing loud music` vs `your neighbor was blasting loud music`). No frozen blind gold was rewritten.

## Honest scope and limits

- Proposals remain deterministic failure-driven hypotheses (morphology/lexical mappings/templates/guards) with audit-gated promotion; not autonomous general ILP.
- v0.0869 blind set is historical evidence source; fresh holdout round2 12 is the generalization check in this version and passes 12/12.
- No LLM judge or adaptive fresh Turing in this version.
- Prereg deviation: none.

## Files

- `src/dlm/dialogue_induction.l`, `channel_guide.lst`
- `data/holdout_round2_0871.json`
- `tools/run_inductive_round2_0871.py`
- `out/inductive_round2_0871_report.txt`, `out/inductive_round2_0871.json`, `out/inductive_round2_0871_manifest.json`, `out/inductive_round2_0871_audit.json`
- prereg: `00-prereg-0871.sh/.out/.sha256`
- root copies: `/research/dlm_inductive_round2_0871_report.txt`, `/research/dlm_inductive_round2_0871.json`, `/research/dlm_dialogue_timeseries_0871.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0871
./verify.sh
# G-DLM-INDUCTIVE-ROUND2-0871 PASS
# V0871-AGENT-ALL-PASS
```
