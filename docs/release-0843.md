# DLM v0.0843 — context slots, last-question recall, literal multi-answer, anti-repeat

Base `dlm_v0.0842` untouched; reference trees untouched; core 10 files / 2500 lines unchanged; grammar profile 15 files unchanged (`src/dlm/neurosym_chat.l` edited); external Superintelligence-1 weights only; no `.safetensors` in tree.

## Repairs applied

1. Annoyance slot `*nc-u-annoy*` set to `delivery_app`; package/box/app/mute/uninstall follow-ups return concrete package contents (charger + AA batteries) and mute action directly.
2. Location branch no longer triggers on the word `sitting` alone; requires actual where/city/raining/weather/warm question.
3. Previous-question slots `*nc-last-user-q*` / `*nc-prev-user-q*`; recall branch answers "what was the last question I asked you? just repeat it back" with the previous user question.
4. Literal/short-answer guard (`nothing else`, `just answer`, `literally`, `two short answers`, `one short answer`, `one word`, etc.) suppresses narrative branches and returns only arithmetic/color answers.
5. `nc-cooking` uses line-level anti-repeat selection; package answers have two non-identical variants.

## Deterministic gate: `G-DLM-TURING-CONTEXT-0843` — 18/18 PASS

`tools/run_turing_context_0843_bench.py` replays the old v0.0833 sequence and the v0.0842 fresh failure sequence. It checks old repairs, package follow-up, last-question recall, literal arithmetic+banana output, absence of kitchen/stir-fry/location pollution, profile/core shape, base untouched, no weights, manifest hashes. Suite `V0843-AGENT-ALL-PASS`; manifest `out/turing_context_0843_manifest.json`.

Observed deterministic replay:
- package follow-up -> `It was just a replacement phone charger and a pack of AA batteries... I muted the app...`
- last question recall -> `You asked: <previous question>`
- literal prompt -> `51. A ripe banana is yellow.`

## Fresh qwen4-max Turing re-test — negative

Fresh run (`out/turing_llm_judge_run_0843.txt`, `out/turing_llm_judge_audit_0843.json`):

- Verdict: **machine**, confidence **95**, human_likeness **2**, coherence **3**, `pass_human=false`; 6 turns, 25.77s.
- Judge opening: "what's the last thing you did that made you lose track of time?" DLM answered with clock `It is around 4:20 in the afternoon here in Seoul.` + morning reading line; judge followed up on the morning/afternoon contradiction, book title, location, fish, then tomato/arithmetic; DLM repeatedly emitted the ocean-book fact verbatim across turns, appended it to tomato answer, mixed a pasta story and fish line into arithmetic/tomato response.
- Interpretation: the repair plan fixed the previous package/literal path in deterministic replay, but the fresh judge took a different opening and exposed broader branch-selection problems:
  - `clock?` triggers on `lose track of time` because it sees `time` + `it`;
  - additive bag-of-keywords social branches append unrelated facts (ocean book, pasta, fish) to a single-turn answer;
  - repeated exact facts persist because multiple branches/lines share content and recent-line tracking is not effective across all paths;
  - slot/state contradictions (4:20pm vs "morning felt slow") are not reconciled.
- Current best judgment remains: targeted regex repairs are whack-a-mole; the dialogue controller needs a single-intent router / explicit question-slot resolver before generating one answer, not additive keyword branches.

## Honest limits

- Gate PASS certifies deterministic replay repairs only; fresh Turing verdict remains machine.
- Fresh qwen4-max questions differ across runs; confidence/human_likeness are not controlled score comparisons.
- Next architectural step: replace additive `nc-social` keyword push-list with a single-intent/priority resolver (question type + slot state -> one answer), explicit clock/time-intent guard, per-turn recent-fact suppression, and contradiction checks between stored time-of-day and generated text.
