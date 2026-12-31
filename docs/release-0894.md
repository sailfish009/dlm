# dlm_v0.0894 — paired judge evaluation of proof-carrying experience rules on frozen 12-turn script

## Scope
- Base: `dlm_v0.0893` frozen; no native source change. New shell harness `tools/paired_0894.sh` (bash/coproc/curl/jq; no Python), fresh native Maru agent per arm.
- Shell gate `G-DLM-PROOF-EXPERIENCE-EVAL-0894` **59 CHECK PASS**, suite `V0894-DLM-PROOF-EXPERIENCE-EVAL-ALL-PASS`.
- Frozen `data/open_script_0872.json` 12 turns; qwen4-max rubric (relevance/semantic_fidelity/coherence 0-10, human_likeness 1-10); 12/12 scored per arm.

## Arms
- **baseline**: channel_guide DM router + rotating realization + 13 overlay rules; xpsnapshot/xpsync; no approved experience rules.
- **learned (proof-carrying)**:
  - first `:xkpromote lex cracked laugh` without witness → `reject|missing_witness` (no event);
  - then 3 lex + 4 real candidates each with `:xkwitness` + `:xkpromote`:
    - `lex cracked→laugh`, `lex meal→breakfast`, `lex into→like`
    - `real breakfast "Breakfast was {VALUE}, and it hit the spot."`
    - `real laugh_cause "I got a laugh out of {VALUE}."`
    - `real smile_cause "What made me smile was {VALUE}."`
    - `real book_title "It was called {VALUE}."`
  - `xkstatus witnesses=7|rules=7|certs=7|rejected=1|lex=3|fact=0|real=4|events=21`;
  - independent shell sha256sum oracle recomputes certs and 21-event chain h1..h21; `esverify ok|21|h21`.

## Observed results (final verify run)
| arm | coverage ok | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|---:|
| baseline | 4/12 | 6.083 | 5.833 | 6.167 | 3.250 |
| learned (proof-carrying) | **6/12** | **6.167** | 5.833 | **6.667** | **4.083** |

- Learned realized responses include `I got a laugh out of a dog video on a couch.`, `Breakfast was leftover pizza, and it hit the spot.`, `It was called The Hidden Ocean.`, `What made me smile was a surprise phone call from a friend.`
- Coverage 4→6; relevance +0.083; semantic unchanged; coherence **+0.500**; human_likeness **+0.833**. All rule promotions passed witness+checker+certificate; missing-witness candidate rejected; unrelated rules remain isolated.

## Limits
- Single judge session per arm, 12-turn fixed script; judge noise; no adaptive blind Turing in this version. Proof-carrying kernel verifies witness/certificate/retraction mechanics; it does not yet verify semantic truth of every fact/revision beyond witness policy. Learned rules are 3 token lex + 4 FOCUS realization templates; fact learning not exercised in this paired run.
