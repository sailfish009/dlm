# DLM v0.0867 — typed dialogue meaning IR, answer plans, and faithful NL realization

Base `dlm_v0.0866`; ledger prefix v0866 (171 records) preserved; grammar profile 15 files unchanged; reference trees untouched; optional guide grows with `src/dlm/dialogue_meaning.l`; no S1/model answers (`s1_used=false`, `model_loaded=false`); no `.safetensors` in tree.

## Motivation

v0.0866 open-domain ON failed because the flat `:dlp` frame `(coarse intent, rooted token bag)` discarded question focus/answer type/context and returned stored raw responses. This release implements the first minimal stagewise replacement:

```text
NL utterance
  -> DM-IR: dialogue_act, qtype, focus, predicate, arg, polarity, quantifier,
            unresolved pronoun, context entity
  -> typed symbolic store / dialogue memory
  -> answer plan: status, value, evidence, stance, discourse move
  -> deterministic template realization (no raw corpus response path)
```

## Implementation

- `src/dlm/dialogue_meaning.l` (Maru native, optional guide module):
  - `:dmparse` NL -> typed DM-IR
  - `:dmload <tsv>` typed store facts
  - `:dmanswer` DM-IR -> symbolic lookup/understanding -> answer plan -> NL realization
  - `:dmcontext`, `:dmstatus`, `:dmreset`, `:dmcontextreset`
  - explicit `clarify` for unresolved pronoun and `abstain` for unsupported questions
  - dialogue memory for user statement ("my ... made me laugh") and recall question
- Proposed arm combines existing logic route (`:symcode`/`:sctypecheck`/Horn) with `:dmanswer`. Raw `:dlpask` response path is excluded from proposed arm.
- Baseline arm reproduces v0.0866 ON routing (`:symcode` -> `:dlpask` -> `:gtalk`) with a **controlled lexical-overlap distractor corpus** (`data/dm_distractor_corpus_0867.tsv`, 14 pairs) to isolate the flat frame mechanism.
- Symbolic store `data/dm_store_0867.tsv`: 8 typed persona/knowledge facts.
- Fixed benchmark `data/dm_probes_0867.json`: 18 probes in 3 sequences (single 12, book context 4 including pronoun "it", user memory 2).

## Observed results (deterministic, CPU-only, no S1)

| arm | correct | parse | plan value | evidence | faithful | context | clarify/abstain |
|---|---:|---:|---:|---:|---:|---:|---:|
| baseline v0.0866 ON (flat retrieval) | **0/18** | - | - | - | - | 0/6 | 0/3 |
| proposed DM-IR + plan + realization | **18/18** | 18/18 | 18/18 | 18/18 | 18/18 | 6/6 | 3/3 |
| proposed without dialogue context (ablation) | **16/18** | 16/18 | 16/18 | 16/18 | 17/18 | 4/6 | 3/3 |

- Logic regression: **6/6** unchanged via existing `:symcode`/Horn route.
- Context ablation: resetting context/store before each probe loses `book_mention_it` and `user_recall_laugh` (context 4/6; correct 16/18), showing pronoun/dialogue-memory probes depend on symbolic context.
- Baseline responses show the mechanism directly: laugh probes -> "Ask the patient about anemia..."; breakfast -> "Define clear objectives... for remote teams"; doctor -> "Music genres include..."; etc.
- Gate `G-DLM-TYPED-DIALOGUE-0867`: **19/19 PASS** (measurement/integrity + target stage metrics).
- Ledger: v0866 prefix + 5 records (3 arms + logic + summary) = **176 records**.
- Ledger SHA-256: `89ec14ebf23f1923f238102ad76f77fe1336891f3a2b6a21b1c9a1f71e336a65`
- Manifest SHA-256: `b210e1b2c1ebc97b3808090d67c135eb77c2dd0521544f501478087e021bf46f`

## Honest scope and limits

- The 18/18 result is on a **small controlled semantic fragment** with hand-specified grammar patterns, 8-store facts, and template realization. It demonstrates that a typed meaning/answer-plan/realization path can preserve focus, answer type, evidence, context, negation/quantifier, clarification, and abstention; it is not general open-domain NLU and does not establish Turing human-likeness.
- Baseline 0/18 uses a controlled distractor corpus chosen to expose lexical-overlap mismatch; it is a mechanism-isolation test, not a corpus-scale performance estimate. The real v0.0866 OASST Turing transcript showed the same qualitative failure.
- The parser supports a small set of surface patterns/lexicon items (laugh cause, breakfast, doctor/human role, book title/mention, tea/coffee likes, pronoun ambiguity, unsupported, user memory). Held-out paraphrases within this fragment pass, while outside-fragment questions abstain.
- No fresh qwen4-max Turing run was part of this preregistered experiment; v0.0867 is a stagewise gate, and Turing evaluation comes after expanding parser/IR coverage and integrating with the live dialogue path.
- Prereg deviation: none.

## Files

- `src/dlm/dialogue_meaning.l`, `channel_guide.lst`, `data/dm_store_0867.tsv`, `data/dm_distractor_corpus_0867.tsv`, `data/dm_probes_0867.json`
- `tools/run_typed_dialogue_0867.py`
- `out/typed_dialogue_0867_report.txt`, `out/typed_dialogue_0867.json`, `out/typed_dialogue_0867_manifest.json`, `out/typed_dialogue_0867_audit.json`
- prereg: `00-prereg-0867.sh`, `00-prereg-0867.out`, `00-prereg-0867.sha256`
- root copies: `/research/dlm_typed_dialogue_0867_report.txt`, `/research/dlm_typed_dialogue_0867.json`, `/research/dlm_dialogue_timeseries_0867.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0867
./verify.sh
# G-DLM-TYPED-DIALOGUE-0867 PASS
# V0867-AGENT-ALL-PASS
```
