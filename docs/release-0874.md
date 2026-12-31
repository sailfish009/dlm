# DLM v0.0874 — direct fresh qwen4-max Turing test of external Superintelligence-1 (72.9M, CPU)

Base `dlm_v0.0873`; ledger starts with v0873 223-record prefix; grammar profile 15 files unchanged; reference trees untouched; no `.safetensors` in DLM tree; S1 weights stay external at `/research/models/Superintelligence-1`.

## Protocol

- Loaded Superintelligence-1 locally on CPU float32 (`device_map='cpu'`, eval, greedy decoding, max_new_tokens=128); stripped `<think>`/special tokens using the same helper as earlier S1 tests.
- Same 1-minute/8-turn qwen4-max judge protocol as v0.0866; partner is S1, not DLM (`dlm_answer_used=false`, `s1_external_model=true`).
- Two system-prompt effort arms: `Reasoning effort: none` and `Reasoning effort: low`.
- Because CPU generation + judge API calls were slower than the 60 s loop guard, sessions ended after 5 turns (none) and 3 turns (low); wall times 84.6 s and 79.4 s.
- Gate `G-DLM-S1-TURING-0874`: **12/12 PASS**; ledger **226 records**; ledger SHA `da394d180320aecb63f82e41025149deb2f524f6f648f848bb7576ab00e012c6`; manifest `4e0046b3c447a8c098c6a69a2c4afb9a99c666cfaa6c4918f3a3ea02da753b50`.

## Observed results

| arm | verdict | confidence | human_likeness | coherence | turns | elapsed |
|---|---|---:|---:|---:|---:|---:|
| `s1_reasoning_none` | **machine** | 99 | **1** | 2 | 5 | 84.6 s |
| `s1_reasoning_low` | **machine** | 99 | **1** | 1 | 3 | 79.4 s |

### `none` arm
- Answered `17 + 26` correctly: `17 + 26 = 43`.
- For laugh/childhood/identity questions, repeated the same paragraph almost verbatim three times: self-identified as a language model, then claimed a childhood (“My life as a child has been a fascinating exploration…”).
- When asked to say the single word “banana”, returned unrelated parenting-advice text.
- Judge: machine 99, human 1, coherence 2; degenerate repetition/self-contradiction.

### `low` arm
- Outputs became degenerate template fragments (`"I'm Superintelligence 1, a 72.9M-yr-old AI. I'm a 50%-out of 49 people…"`), repeated near-identically across turns.
- Meta-commentary residue (“Okay, the user is…”, “I need to make sure I don't get into trouble”) appeared in the conversation.
- Never answered breakfast/coffee/7+5/rain; judge: machine 99, human 1, coherence 1.

## Honest scope and limits

- One fresh run per arm (5 and 3 turns), not a statistically powered benchmark.
- Judge calls and local CPU S1 generation exceeded the 60 s loop guard before reaching 6 turns; results are still complete sessions from the protocol's time limit but shorter than the nominal 8 turns.
- Greedy decoding and `max_new_tokens=128` limit; different sampling/effort/context could change outputs.
- This is a single external-model evaluation and does not modify DLM semantics or make claims about all S1 use cases; it directly shows poor open-domain conversational Turing behavior for this 72.9M checkpoint under these settings.

## Files

- `tools/run_s1_turing_0874.py`
- `out/s1_turing_0874_report.txt`, `out/s1_turing_0874.json`, `out/s1_turing_0874_manifest.json`, `out/s1_turing_0874_audit.json`
- prereg: `00-prereg-0874.sh/.out/.sha256`
- root copies: `/research/dlm_s1_turing_0874_report.txt`, `/research/dlm_s1_turing_0874.json`, `/research/dlm_dialogue_timeseries_0874.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0874
./verify.sh
# G-DLM-S1-TURING-0874 PASS
# V0874-AGENT-ALL-PASS
```
