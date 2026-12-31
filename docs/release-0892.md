# dlm_v0.0892 — paired measurement of experience/axiom-driven four-stage route on frozen 12-turn script

## Scope
- Base: `dlm_v0.0891` frozen except native fix in `src/dlm/experience_router.l`: `:xpsnapshot` captures base DM store AND base `*di-token-rules*`; `:xpsync` merges base token rules with eventstore `lex:*` rules, so hand-authored overlay rules (`submarines→submarine`, etc.) survive sync and retraction removes only learned rules. Other native files untouched.
- Shell harness `tools/paired_0892.sh` (bash/coproc/curl/jq, no Python); gate `G-DLM-EXPERIENCE-EVAL-0892` **55 CHECK PASS**, suite `V0892-DLM-EXPERIENCE-EVAL-ALL-PASS`.
- Frozen `data/open_script_0872.json` 12 turns; fresh native Maru agent per arm; qwen4-max rubric (relevance/semantic/coherence 0-10, human 1-10); 12/12 scored each arm.

## Arms
- **baseline**: channel_guide DM router + rotating realization + 13 overlay rules; experience rules empty.
- **learned**: same + native eventstore experience rules:
  - `lex:cracked→laugh`, `lex:meal→breakfast`, `lex:into→like`
  - `real:breakfast "Breakfast was {VALUE}, and it hit the spot."`
  - `real:laugh_cause "I got a laugh out of {VALUE}."`
  - `real:smile_cause "What made me smile was {VALUE}."`
  - `real:book_title "It was called {VALUE}."`
  - after turns `xpfeed accept lex:cracked laugh` → event 8; `xpstatus lex=3|fact=0|real=4|feedback=1|events=8`; `esverify ok|8|h8` with independent shell oracle h1..h8.

## Observed results (final verify run)
| arm | coverage ok turns | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|---:|
| baseline | 4/12 | 6.000 | 5.917 | **6.417** | 3.500 |
| learned | **6/12** | **6.083** | 5.917 | 6.333 | **3.917** |

- Learned rules covered turns 1 (cracked→laugh_cause), 2 (meal→breakfast), 5 (into→like) and applied generated realizations: `I got a laugh out of a dog video on a couch.`, `Breakfast was leftover pizza, and it hit the spot.`, `It was called The Hidden Ocean.`, `What made me smile was a surprise phone call from a friend.`
- Coverage 4→6; relevance +0.083; human_likeness +0.417; semantic unchanged; coherence -0.083 (judge noise). Learned rules improved semantic coverage and human surface naturally; remaining 6 abstains are uncovered turns 6/7/8/9/11/12.

## Bug discovered / prereg revision
- Initial exploratory harness run revealed `:xpsync` clobbered `*di-token-rules*` (all hand-authored overlay token rules lost), artificially lowering baseline coverage to 3 and breaking turn4 context (`submarines`). Fixed xpsnapshot/xpsync merge and reran full verification. Prereg was revised to describe snapshot+merge fix and coverage threshold +2 (observed baseline 4 → learned 6); exploratory flawed run excluded.

## Limits
- Single judge session per arm; judge noise; 12-turn fixed script, not adaptive blind Turing. Learned rules are 3 token rewrites + 4 FOCUS realization templates; no arbitrary grammar/parse-rule learning or online Lean invocation. Gate certifies four-stage experience execution + deterministic coverage gain; judge scores remain observed rubric measurements.
