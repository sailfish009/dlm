# DLM v0.0870 — failure-driven inductive proposal → audit verification → promotion overlay (frozen v0.0868 DM-IR)

Base `dlm_v0.0869`; ledger starts with v0869 190-record prefix; grammar profile 15 files unchanged; reference trees untouched; **`src/dlm/dialogue_meaning.l` and `data/dm_store_0868.tsv` frozen unchanged from v0.0868**; no S1/model answers; no `.safetensors`.

## What was built

- New optional native overlay `src/dlm/dialogue_induction.l` (added to `channel_guide.lst`):
  - dynamic token rewrites (`:ditoken from to`)
  - grammar templates (`statement_when`, `recall_mention`)
  - guards (`book_qualifier`, `empty_response`)
  - `:dianswer` applies promoted overlay, then calls frozen `dm-answer`
  - `:direset`, `:dienable`, `:distatus`
- Proposal–verification loop (`tools/run_inductive_loop_0870.py`) generated 11 candidates from v0.0869 blind failure evidence:
  - accepted 10: `guard_book_qualifier`, `guard_empty_response`, `grammar_statement_when`, `grammar_recall_mention`, `lex_physician_doctor`, `lex_enjoy_like`, `lex_fond_like`, `morph_submarines_submarine`, `morph_smiled_smile`, `morph_laughed_laugh`
  - rejected 1: `bad_lex_physician_human` (`target_failed:cov_doctor`; **unsound accepted = 0**)
- Audit per candidate after resetting runtime/store/overlay: apply accepted rules + candidate, check target tests, v0.0868 regression 33/33, ambiguous 4/4, existing OOD abstentions 9/9; promote only if all pass; rejected reasons recorded in ledger.
- Fresh controlled holdout `data/holdout_induction_0870.json` (12 probes): unseen paraphrase/context/counterexample cases, evaluated only after promotion.

## Observed results (deterministic, CPU-only, no S1)

| evaluation | result |
|---|---:|
| accepted / proposed | **10 / 11** |
| rejected unsound candidate | **1** (`unsound_accepted=0`) |
| regression v0.0868 33 probes | **33/33** |
| fresh controlled holdout 12 | **12/12** |
| v0.0869 frozen blind 42 re-eval | **36/42** (was 30/42) |
| blind covered single | 18/20 (was 14/20) |
| blind covered context | 4/8 (was 3/8) |
| blind ambiguous clarify | 4/4 |
| blind OOD abstain | **10/10** (was 9/10, 1 hallucination fixed by qualifier guard) |
| blind parse / value / evidence / faithful | 40 / 36 / 41 / 42 |
| logic regression | **6/6** |

- Gate `G-DLM-INDUCTIVE-LOOP-0870`: **20/20 PASS**; ledger **204 records**; ledger SHA `4db33a909284117e871b93edaee399b71c2ebc89492ee4c5c77220ccc6726e84`; manifest `c71c413a3b865d7ba6f85fddfd93a2582dd9f560c3182912c89cfc53d7155c42`.

## Residual blind failures (6/42, reported honestly)

1. `cov_not_like_jazz`: “Is it true that jazz isn't really to your taste?” -> abstain; synonym/negation paraphrase outside lexical overlay.
2. `cov_not_like_coffee`: “So coffee isn't really something you like?” -> returns `no` but expected `yes`; contraction negation `isn't` not detected by frozen polarity parser (false negative polarity).
3. `ctxC_t2`: “What was it I mentioned before that put a smile on my face?” -> routes to assistant `smile_cause` instead of user recall; another recall-mention surface form.
4. `ctxC_t1`: “I smiled when my friend sang a song in the kitchen.” -> overlay now correctly stores `your friend sang a song in the kitchen`; frozen blind gold expected `your friend singing a song in the kitchen` (LLM paraphrase wording drift).
5. `ctxD_t1`: “I laughed because my neighbor was blasting loud music.” -> overlay stores `your neighbor was blasting loud music`; frozen blind gold expected `your neighbor playing loud music` (wording drift).
6. `ctxD_t2`: “What did I mention a moment ago that made me laugh?” -> overlay now correctly recalls `your neighbor was blasting loud music` instead of failing; frozen blind gold expected `your neighbor playing loud music` (wording drift).

The three wording-drift cases are semantic fixes whose exact blind gold reflects the earlier LLM paraphrase rather than the generated surface; we did not rewrite the frozen v0.0869 blind gold.

## Honest scope and limits

- The proposer is **deterministic failure-driven hypothesis generation** (hand-seeded lexical analogies, morphology, grammar templates, guards from observed v0.0869 failures). It is a proposal–verification loop, not autonomous general rule induction/ILP.
- The audit suite is small and curated; holdout 12 is fresh and controlled, while the v0.0869 blind set was the proposal evidence source and is reported only as historical diagnostic.
- Base `dialogue_meaning.l`/store stay frozen; overlay rules are token-level and pattern-specific; no broad semantic parser or OOD qualifier grounding general solution yet.
- No LLM judge or adaptive fresh Turing in this version.
- Prereg deviation: none.

## Files

- `src/dlm/dialogue_induction.l`, `channel_guide.lst`
- `data/holdout_induction_0870.json`
- `tools/run_inductive_loop_0870.py`
- `out/inductive_loop_0870_report.txt`, `out/inductive_loop_0870.json`, `out/inductive_loop_0870_manifest.json`, `out/inductive_loop_0870_audit.json`
- prereg: `00-prereg-0870.sh/.out/.sha256`
- root copies: `/research/dlm_inductive_loop_0870_report.txt`, `/research/dlm_inductive_loop_0870.json`, `/research/dlm_dialogue_timeseries_0870.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0870
./verify.sh
# G-DLM-INDUCTIVE-LOOP-0870 PASS
# V0870-AGENT-ALL-PASS
```
