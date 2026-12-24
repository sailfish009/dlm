# dlm v0.0643 — REPL-native deductive MeowLLM language learner

Base: `dlm_v0.0642`; benchmark: `/research/MeowLLM` 38 held-out
`EVAL_PROMPTS` + independent `meow.rules` evaluator; runtime
`maru_v0.0027`. Prereg: `00-prereg-0643.sh`
(`00-prereg-0643.sha256`). Gate: `G-DLM-REPL-MEOW-DEDUCE`; suite
`V0643-AGENT-ALL-PASS`.

## What was built

A new Maru module `src/dlm/meow_deduce.l`, loaded in the DLM REPL, learns
inside the REPL via:
- `:meowingest PATH` — ingests a balanced 3000-row TSV (200 rows from
  each of MeowLLM's 15 train categories) and records cue axioms
  (input word -> category counts), sentence axioms (output sentences per
  category), and output-word support.
- `:meowfit` — derives category keyword support from learned output words
  (count/exclusivity; no hand-written keyword list).
- `:meowask PROMPT` — derives category by cue-support accumulation and
  generates a response by composing up to two learned sentence axioms
  ranked by support counts.

Python is restricted to TSV conversion (`tools/prepare_meow_train.py`)
and the independent evaluator/driver (`tools/run_meow_repl_bench.py`).
No gradients and no Python learning.

## Observed

- Learning session: actual DLM/Maru REPL (`@@MEOW-OUT (repl ...)`);
  ingest status **3000 rows, 15 categories, 745 sentences, 493 words,
  11909 cue updates**; persistence of status across commands.
- No eval-prompt overlap in train subset: **0**.
- On MeowLLM 38 held-out prompts:
  - in-domain category judgement: **28/30 = 93.3%**;
  - MeowLLM weak gate (`passes_filters`): **36/38 = 94.7%**
    (published MeowLLM overall weak gate: **84.2%**);
  - strict non-vacuous gate (always category keyword, >6 words,
    hard-negative cat vocab): **36/38 = 94.7%**;
  - proof-support positive on all 38 queries.
- Shuffled-category control (same 3000 rows, category labels shuffled):
  weak **14/38 = 36.8%**, strict **14/38 = 36.8%**.
- Trivial constant `"hello."`: weak gate **38/38 = 100%**, strict
  gate **0/38** — documented as the reason strict gate is primary.
- Gate: `G-DLM-REPL-MEOW-DEDUCE PASS`; suite `V0643-AGENT-ALL-PASS`.

## Interpretation / limits

- DLM matches/exceeds MeowLLM's **published** 84.2% weak overall pass
  rate on its own 38-prompt suite and reaches 93.3% in-domain category
  judgement; strict 94.7% is a stricter derived metric whose MeowLLM
  checkpoint score was not measured (checkpoint absent in repo).
- Generation composes learned sentence axioms (two-slot recombination);
  it is a proof-support symbolic baseline, not free-form neural language
  generation. Failures are category confusions: naps->being_picked_up
  and rain->vacuum.
- Training used a 3000-row balanced subset; full 19k train and
  persistence/load of learned state remain follow-ups.
