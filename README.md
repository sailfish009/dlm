# DLM v0.0861

Local CPU-only DLM stack: deductive proof/arithmetic kernel, grammar-profile
dialogue REPL, VeIR arithmetic/language bridge, CPU-only code-agent pilot,
external Superintelligence-1 integration, deductive-paper dialogue, a
cumulative dialogue time-series ledger, typed/audited symbolic code, and
symbolic answer routing for dialogue/Turing probes. Runtime:
`maru_v0.0034`. Core 10 files / 2500 lines and grammar profile 15 files stay
within the gate budget. External model weights live outside the tree at
`/research/models/Superintelligence-1`; no `.safetensors` file is stored here.

## Turing test (fresh qwen4-max) — OFF vs symbolic-routing ON

![DLM v0.0861 Turing test transcript](assets/turing_test_0861.png)

Fresh 1-minute/8-turn qwen4-max Turing runs (`tools/run_turing_routing_0861.py`):
- OFF (existing `:gtalk`): **machine**, confidence 96, human_likeness 2,
  coherence 3, 7 turns.
- ON (`:symcode` → `:sctypecheck` → Horn closure/ambiguity → realization,
  with fallback): **machine**, confidence 94, human_likeness 2, coherence 2,
  6 turns.
- Both runs remain negative. The judge question paths differ between runs;
  the controlled comparison is the deterministic probe battery below.
- Transcript: `out/turing_routing_0861.txt`, `out/turing_routing_0861.json`;
  image: `assets/turing_test_0861.png` (root copy
  `/research/dlm_turing_test_0861.png`).

## Symbolic answer routing ON/OFF (v0.0861)

```bash
cd /research/dlm_v0.0861
./verify.sh
# G-DLM-SYMBOLIC-ROUTING-0861 PASS
# V0861-AGENT-ALL-PASS
```

- Deterministic arm uses no S1/model (`s1_used=false`, `model_loaded=false`):
  - OFF: existing DLM `:gtalk` grammar replies.
  - ON: `:symcode` → `:sctypecheck` → Horn closure/ambiguity → deterministic
    NL realization; literal arithmetic+color utterance returns a concise
    direct answer; `ABSTAIN|unsupported_pattern` falls back to `:gtalk`
    identically in a fresh runtime.
- Deterministic results:
  - logic probes correct: OFF **0/6** → ON **6/6** (symbolic route used 6/6)
  - literal arithmetic+color probe: concise `51. A ripe banana is yellow.`
    with no kitchen pollution (OFF and ON)
  - unsupported sentence: ON fallback identical to OFF
- Gate `G-DLM-SYMBOLIC-ROUTING-0861`: **13/13 PASS**; suite
  `V0861-AGENT-ALL-PASS`.
- Ledger: `data/dialogue_timeseries_0861.jsonl` = v0860 142-record prefix +
  3 routing records + summary = **146 records**; SHA-256
  `c7e728f2b6f7807f53ccf7ef97bf8b1e5487fd3e4c63f5d2ceb5e2717ba761e2`;
  deterministic manifest
  `a90a885f778e0358fb4daa14032af93c570c8383cdce973039f47bb03744ef40`.
- Interpretation: routing gives strong gains on covered logic/directness
  probes and preserves fallback; open-domain human-likeness still relies on
  fallback grammar and remains negative in the fresh judge run.

## Core capabilities and recent milestones

- **v0.0860**: Vastitas-inspired typed predicate/arity gate and proof-status
  audit lane (`:sctypecheck`, `:sctypeadd`, `:scaudit`, `:scpromote`);
  base6 exact/typecheck 6/6; unknown predicates rejected; pre-audit promotion
  rejected; three self-expanded candidates promoted `verified`; gate 16/16.
- **v0.0859**: symbolicization ablation; NL-only 1/6 vs symbolic 6/6;
  unseen transfer 0/3 → 3/3 after self-expansion; retraction effects 2/2;
  gate 14/14.
- **v0.0858**: DLM self-expansion from its abstain log; proposed/accepted
  `has_rule`, `lex_possesses`, `all_plural` 3/3; unsupported sentence stays
  `ABSTAIN|unsupported_pattern`; gate 13/13.
- **v0.0857**: DLM-only grammar/lexicon expansion plus abstention; base6
  6/6, unseen generic concept exact, five abstains, three post-expansion
  exact; gate 18/18.
- **v0.0856**: DLM-primary NL → symbolic Horn code generation; DLM
  generation exact 6/6; S1 stance assistance first 1/6 → final 6/6 through
  DLM verification; gate 11/11.
- **v0.0855**: S1 free line-oriented symbolic code translation; parse-valid
  0/6, accepted 0/6 (negative result); gate 10/10 for measurement integrity.
- **v0.0854**: NL → symbolic JSON; free JSON parse 1/6 accepted 0/6;
  constrained field decoding first 0/6 → final 6/6 with DLM field feedback;
  gate 12/12.
- **v0.0853**: dialogue meaning verification with hidden Horn premises;
  S1 first 2/6, DLM feedback final 6/6; gate 12/12.
- **v0.0852**: correction prompt masking; control 0/4 vs masked 1/4 first
  shot, final 4/4 both; gate 11/11.
- **v0.0851**: S1 corrects/verifies DLM conversation; review 4/4 first,
  correction 0/4 first → 4/4 after DLM verifier; 4 dialogue axioms retained;
  gate 13/13.
- **v0.0850**: Maru VeIR-gated arithmetic prompt axioms; `x - x = 1`
  rejected (actual 0 vs expected 1), 3 identities accepted; gate 13/13.
- **v0.0849**: Horn axiom gate; 2 accepted, 2 rejected
  (`missing_anc_a_c`); gate 12/12.
- **v0.0848**: S1 prompt-style selection; stuck on `fewshot`, adaptive
  5/12 vs plain baseline 9/12; gate 10/10.
- **v0.0847**: fixed-library replication; empty 8/12, old fixed 5/12,
  dummy 2/12; generic prompt/context interference identified; gate 11/11.
- **v0.0844–0.0845**: dialogue-progress audit and cumulative time-series
  journal across open-ended Turing, structured S1↔DLM feedback, and fixed
  natural-dialogue checkpoints.
- **v0.0836–0.0841**: three-way human+DLM+Superintelligence-1 REPL,
  S1-guided experiment loop, Horn structure feedback, deductive paper
  dialogue, and S1 post-hoc Turing review/repair.
- **v0.0834–0.0835**: CPU-only code-agent pilot over Maru VeIR (public/hidden
  12/12, LLM judge 8.79) and external Superintelligence-1 downloader/deduction
  assist.

## Setup / external model weights

```bash
python3 tools/download_superintelligence1.py --dest /research/models/Superintelligence-1
python3 tools/download_superintelligence1.py --check
```

Required external files: config, tokenizer, custom modeling code, and
`model.safetensors`. Model weights never enter the DLM tree.

## Interactive DLM REPL

```bash
cd /research/dlm_v0.0861
./repl.sh
```

Loads `maru_v0.0034`, grammar profile, verified arithmetic axioms, number
words, web cache, and starts the interactive command loop. Use
`:gtalk <message>` to chat; `:help`, `:quit`.

## Gates / artifacts

- `./verify.sh`: downloader check, no-weights check, symbolic-routing gate
  (`G-DLM-SYMBOLIC-ROUTING-0861`), suite `V0861-AGENT-ALL-PASS`.
- Deterministic audit: `out/symbolic_routing_0861_audit.json`; manifest:
  `out/symbolic_routing_0861_manifest.json`; ledger:
  `data/dialogue_timeseries_0861.jsonl`.
- Fresh Turing: `out/turing_routing_0861.txt`,
  `out/turing_routing_0861.json`,
  `out/turing_routing_0861_manifest.json`.
- Release details: `docs/release-0861.md`; earlier releases `docs/release-0860.md`
  through `docs/release-0834.md`.
