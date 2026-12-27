# DLM v0.0846 — dialogue time-series transfer test on relation/entity-renamed Horn tasks

Base `dlm_v0.0845` ledger/grammar untouched; no grammar changes in v0.0846; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors` in tree.

## What was appended

`data/dialogue_timeseries_0846.jsonl` copies the 24-record v0.0845 ledger byte-for-byte (prefix match checked) and appends 3 new rounds on relation/entity-renamed versions of the same 12 Horn tasks (`zr*`/`ze*` fresh names; same rule structures; exactly one kernel-valid option per task):

| round | library in S1 prompt | first-attempt correct | recovered via DLM feedback | final sound | mean checks | library start→end |
|---|---|---:|---:|---:|---:|---:|
| transfer_control_empty_library | empty | **8/12** | 4 | 12/12 | **1.417** | 0→0 |
| transfer_round1_old_library | old 11 unique original rules | **2/12** | 10 | 12/12 | **2.417** | 11→21 |
| transfer_round2_expanded_library | old + renamed accepted rules | **4/12** | 8 | 12/12 | **2.167** | 21→21 |

## Key observation: no positive library transfer; old library can hurt

- Empty-library renamed control: S1 first-attempt **8/12**, mean checks 1.417.
- Adding the old original-name verified library drops S1 first-attempt to **2/12** and raises mean checks to 2.417 — **negative transfer / context distraction**.
- Using the expanded old+renamed library recovers only to **4/12** / 2.167, still below the empty-library control.
- DLM kernel counterexample feedback still recovers all errors and keeps final sound **12/12** every round.
- This result also revises the v0.0845 interpretation: the v0.0845 round1→2 first-attempt jump (4/12→8/12) cannot be attributed cleanly to library memory; it may be confounded by prompt/task/order effects. The v0846 control shows the library can degrade S1 ranking instead of helping.

## Gate `G-DLM-DIALOGUE-TIMESERIES-0846`: 10/10 PASS

Checks: ledger exists and seq strict; prefix matches v0.0845; 3 transfer rounds with expected labels; final sound 12/12 each; library metrics (control 0, old-library start 11, expanded start 21); prior history retained (≥8 Turing, ≥5 battery, ≥3 Horn rounds); manifest hashes; no weights; base grammar unchanged. Suite `V0846-AGENT-ALL-PASS`. Ledger SHA-256 `e7da10d95b48e951ea050c1b1dc451d38bd288600fbb8d37a4d78af277f0b30c`; manifest `7f61178809345752c7ffb1f253b8f8a2a98e19ec45cbdd7823136d73dbca2790`.

## Interpretation and next measurement

- Time-series ledger now captures both positive-looking and negative transfer rounds, with controls. The honest finding is **non-monotonic/negative transfer** under the current S1 72.9M prompt format: more verified rules in the prompt can hurt S1 ranking.
- DLM feedback remains the robust stabilizer: accepted final structures are kernel-sound 12/12 regardless of S1's first-attempt degradation.
- Next experiment should isolate library format/order effects (e.g., compact structural schema vs full rule text, empty vs library prompt length control) before claiming dialogue-memory gains. No behavioral edits were made in v0846.
