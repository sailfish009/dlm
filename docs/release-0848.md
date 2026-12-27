# DLM v0.0848 — S1-driven prompt evolution in S1↔DLM Horn dialogue

Base `dlm_v0.0847` ledger/grammar untouched; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors` in tree. Only optional guide profile changed (`src/dlm/experiment_guide.l` adds `:pecheck`/`:pereport` prompt-style ledger); core 10 files / 2500 lines and grammar profile 15 files unchanged.

## Experiment

Prompt is treated as a variable part of dialogue leadership: S1 chooses the next prompt style from 5 allowed styles using token log-likelihood over style descriptions, with DLM guide validating/recording selections:
`plain`, `reasoning_steps`, `contrastive`, `fewshot`, `feedback_summary`.

Each prompt includes dynamic history (previous round style, first-attempt/mean-checks metrics, abbreviated counterexamples) plus the style scaffold. Same 12 renamed Horn tasks and identical options as v0847.

## Observed results

| round | S1-chosen style | first-attempt correct | recovered | final sound | mean checks | distinct prompt digests | history entries |
|---|---|---:|---:|---:|---:|---:|---:|
| baseline_fixed_plain | plain (fixed) | **9/12** | 3 | 12/12 | **1.333** | 16 | 0 |
| adaptive_round1 | fewshot | **5/12** | 7 | 12/12 | **1.750** | 21 | 2 |
| adaptive_round2 | fewshot | **5/12** | 7 | 12/12 | **1.750** | 21 | 2 |
| adaptive_round3 | fewshot | **5/12** | 7 | 12/12 | **1.750** | 21 | 2 |
| adaptive_round4 | fewshot | **5/12** | 7 | 12/12 | **1.750** | 21 | 2 |

- Prompt sensitivity is real: baseline plain prompt with explicit style wording scored **9/12**, while v0847's empty-prompt control scored **8/12**; a small prompt wording change moved one task.
- S1 selected **`fewshot` every round**; DLM guide accepted all selections. Dynamic history/counterexample prompt text changed within rounds (21 distinct prompt digests), but S1's style choice did not adapt and rounds 1–4 plateaued at 5/12 / 1.75.
- Adaptive fewshot prompts performed **worse** than fixed plain baseline (9/12→5/12); prompt variation alone did not help, and S1's style-selection reasoning was stuck on one prior-favored style.
- DLM kernel feedback recovered all errors; final sound **12/12** every round.
- Ledger: data/dialogue_timeseries_0848.jsonl = v0847 32-record prefix + 5 prompt-evolution records = 37 records.

## Gate `G-DLM-PROMPT-EVOLUTION-0848`: 10/10 PASS

Checks: ledger prefix v0847 preserved; seq strict; 5 prompt-evolution records; all final 12/12; adaptive styles recorded; prompt variation digests recorded; guide/manifest hashes; no weights; base grammar unchanged. Suite `V0848-AGENT-ALL-PASS`. Ledger SHA-256 `cab24a2b295e63041fcae82adffe495abf928f2ffd2f6deddce139821be789bf`; manifest `a1ede674b3c77cbc731c2a59a9e9659701e6f8fc41704f75bafecb180d1ff445`.

## Honest interpretation

- The hypothesis "prompt must evolve and S1 reasoning is important for prompt" is supported in the sense that prompt wording strongly affects S1 ranking (8 vs 9 vs 5 first-attempt), but the current 72.9M S1 is **not yet a good prompt leader**: it collapses to `fewshot` every round and its style choice degrades performance vs plain.
- DLM guide validation ensures valid styles, but doesn't force exploration/learning of style effectiveness; prompt evolution is formally present but not yet beneficial.
- Next experiment: make S1's prompt selection feedback-conditioned with explicit style-performance evidence and exploration (e.g., DLM guide presents previous style outcome and asks S1 to compare alternatives), and/or let S1 generate a short rationale/revised prompt clause under DLM validation. Do not assume adaptive prompts help until measured.
