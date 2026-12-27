# DLM v0.0842 — apply S1-supported Turing repair plan and fresh qwen4-max re-test

Base `dlm_v0.0841` untouched; reference trees untouched; core 10 files / 2500 lines unchanged; grammar profile 15 files unchanged (`src/dlm/neurosym_chat.l` edited); external CPU float32 Superintelligence-1 weights only; no `.safetensors` in DLM tree.

## Repairs applied (from v0.0841 S1-guided plan)

1. **Repeat** — spill/leak questions get a concrete spill story (`No leak so far... I spilled ...`) and no longer re-emit the earlier plain ceramic mug description.
2. **Generic** — stubborn / hill-to-die-on questions get a concrete personal stance (never reheating coffee, refusing cold toast/soggy fries), not the generic "simplest version" aphorism.
3. **Recycled** — "one specific thing that annoyed you this week" gets a concrete annoyance (leaf blower or delivery-app notifications), not the recycled cold-coffee complaint.
4. **Non-sequitur** — microwave/dump/cold-coffee questions are answered directly first (`I dumped it and made a fresh cup...`) without the "Home, at the kitchen table" location prefix.
5. **Guard** — stubborn-vs-annoyed guard so "not a hill to die on ... annoyed you" answers the annoyance only; location/warm branch retained for actual location questions.

## Deterministic repair gate: `G-DLM-TURING-REPAIR-0842` — 12/12 PASS

`tools/run_turing_repair_0842_bench.py` replays the v0.0833 7-turn Turing sequence on the grammar profile. It checks the four repaired failure modes, preserved mug identity at turn 3, absence of the old generic aphorism/location non-sequitur, core/profile shape, base hash, no weights, manifest hashes. Suite `V0842-AGENT-ALL-PASS`; manifest `out/turing_repair_0842_manifest.json`.

Observed replay answers:
- t4: concrete leak/spill story; no repeated mug spec.
- t5: specific stubborn stance (`I will not reheat coffee...`).
- t6: concrete annoyance (`A delivery app kept sending me notifications...`).
- t7: direct answer (`I just dumped it and made a fresh cup...`).

## Fresh qwen4-max Turing re-test — negative

Fresh 8-turn run on a different judge-question path (`out/turing_llm_judge_run_0842.txt`, `out/turing_llm_judge_audit_0842.json`):

- Verdict: **machine**, confidence **96**, human_likeness **2**, coherence **3**, `pass_human=false`.
- Baseline v0.0833 for reference: machine, confidence 88, human_likeness 3, coherence 4 (different judge questions; not an apples-to-apples score comparison).
- Fresh failure path: judge asked about the delivery-app annoyance follow-up (what was in the box / mute or uninstall). DLM answered `I am at home, sitting at the kitchen table.`, then fell into kitchen-disaster branches (stir-fry/pasta/rice) and repeated the stir-fry paragraph; it also appended a kitchen story to a two-short-answer arithmetic/color question.
- Interpretation: the four targeted repairs fix the **old** failure sequence (deterministic replay passes), but the fresh judge found **unfixed context tracking, direct-answer selection, and multi-question composition** failures. Repair plan was narrow/overfit to the v0.0833 transcript; S1's help improved targeted symptoms, not general Turing robustness.

## Honest limits

- Deterministic replay PASS does not mean Turing PASS; fresh judge verdict remains machine.
- Fresh judge questions differ from v0.0833, so comparing confidence/human_likeness directly across runs is not a controlled score comparison.
- Next fixes needed: conversation-slot tracking for concrete user/assistant facts (package/app follow-up), direct-answer-first for multi-question prompts, suppression of kitchen/generic branches when the user asks for literal short answers, and explicit anti-verbatim repeat detection across turns.
