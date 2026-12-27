# DLM v0.0853 — dialogue logical-meaning extraction + bounded Horn verification

Base `dlm_v0.0852` ledger/grammar untouched; optional guide profile adds `:mlcheck`/`:mlreport`; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`.

## Design (SMACK/KLEE-inspired patterns)

- Natural dialogue is shown to S1; formal Horn premises and query stay hidden in DLM verifier.
- Candidate logical answers are typed as `entailed(atom)`, `not_entailed(atom)`, `ambiguous(slot)`, or wrong-atom options.
- DLM computes Horn closure; accepts entailed/not-entailed/ambiguous-slot decisions against hidden assumptions, rejects missing facts, wrong query atoms, derivable counterexamples, and ungrounded ambiguity with explicit reasons.
- Rejected options return DLM counterexample/reason; S1 retries remaining candidates; accepted meaning text is retained as a verified meaning axiom via DLM guide `:mlcheck`; later prompts include retained meanings.

## Six dialogue-meaning items

1. `cats_entail` — Every cat is an animal; Milo is a cat; is Milo an animal? correct `entailed animal(milo)`.
2. `dogs_absent` — Every dog is an animal; Rex is a dog; is Rex a cat? correct `not_entailed cat(rex)`.
3. `pronoun_ambiguous` — Alice met Beth; "She was tired"; correct `ambiguous pronoun "she" slot`.
4. `time_binding` — Yesterday toast, today rice; what did I eat yesterday? correct `entailed ate(yesterday,toast)`.
5. `ancestor_closure` — recursive parent/ancestor rules; is a ancestor of c? correct `entailed ancestor(a,c)`.
6. `closed_world_absent` — Milo cat, every cat animal; is Milo a dog? correct `not_entailed dog(milo)`.

## Observed results

- S1 first-attempt correct: **2/6** (`cats_entail`, `time_binding`).
- DLM verifier rejected 5 first choices with explicit reasons:
  - `dogs_absent`: `wrong_query_atom:animal(rex)`, then `missing_fact:cat(rex)_not_derivable`
  - `pronoun_ambiguous`: `ambiguous_slot_requires_clarification` for wrong atom/`not_entailed`/`entailed` attempts; finally selected the `ambiguous: pronoun "she" has unresolved slot` option on attempt 4
  - `ancestor_closure`: `counterexample:ancestor(a,c)_derivable` (rejected `not_entailed`)
  - `closed_world_absent`: `wrong_query_atom:animal(milo)`, then `missing_fact:dog(milo)_not_derivable`
- After feedback all 6 items accepted; independently revalidated 6/6; verified meanings 6/6; guide `:mlreport verified_meanings=6`.
- Validator fix before gate completion: unresolved-slot items now reject `entailed`/`not_entailed` options with `ambiguous_slot_requires_clarification`, so `pronoun_ambiguous` correctly accepts only the ambiguity/clarification option.
- Ledger: data/dialogue_timeseries_0853.jsonl = v0852 62-record prefix + 6 turns + summary = 69 records.
- Gate `G-DLM-MEANING-VERIFY-0853`: **12/12 PASS**; suite `V0853-AGENT-ALL-PASS`.

## Manifest / files

- Ledger SHA-256: `3b4331ff9cf3f7ee8e5f2ea5d1d35b37c71a70f3ee79c592e2359b5e0d0f2797`
- Manifest: `69da62af091cc65f333ecd4f27ee55cc0ddf679bb2eee18283a68b8fd26f3a77`
- Report: `out/meaning_verification_0853_report.txt` (root: `/research/dlm_meaning_verification_0853_report.txt`)
- JSON: `out/meaning_verification_0853.json` (root: `/research/dlm_meaning_verification_0853.json`)
- Dialogue transcript: `out/meaning_verification_0853_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0853.jsonl`
- prereg: `00-prereg-0853.*`

## Honest limits

- S1 first-shot logical-meaning extraction is weak (1/6); final correctness comes mainly from DLM verifier counterexample feedback. This is a bounded formal-fragment benchmark with hidden premises, not open-domain semantic parsing.
- `not_entailed` uses Horn-closure open-world evaluation on the small formal fragment; it is not full closed-world negation/contraposition reasoning. Ambiguity is detected only for explicitly flagged unresolved slots.
- This experiment uses the DLM Horn kernel and guide runtime on `maru_v0.0034`; it does not yet link the separate `maru_v0.0035/0036` PEQC prototype.
