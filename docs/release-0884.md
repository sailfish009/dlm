# dlm_v0.0884 — verifier-backed 2-arm Turing-style pilot on dlm_v0.0883 + frozen maru_v0.0071 atomstore replay

## Scope
- Base: `dlm_v0.0883` frozen; new tool `tools/run_turing_0884.py`; judge `qwen4-max` via `/research/models.json`; no model weights in tree.
- Achievements reflected: dlm grammar dialogue agent (`:gtalk`/`:gquery`/`:gremember`), frozen maru_v0.0071 event-sourced atomstore log (`data/atomstore_replay_0071.jsonl`, sha `3c0653f0…e0755`), native Maru runtime v0.0034.
- Gate `G-DLM-TURING-0884`: **24/24 PASS**, suite `V0884-DLM-TURING-VERIFIER-PILOT-ALL-PASS`.
- Gate PASS certifies protocol and measurements valid; judge verdicts are observed outcomes, not promotion.

## Protocol
- Judge blind to arm, identical 6-turn/1-minute Turing system prompt; one session per arm; judge asked to continue for 6 turns; verdict JSON with human|machine, confidence, human_likeness, coherence.
- **Classic arm A**: DLM grammar agent `:gtalk` for every prompt; init numwords/arithload/udreset; no seeded facts.
- **Verifier-backed arm B**: same init + seed grammar memory via `:gremember` with 4 verified declarative facts (`I like cobalt`, `I live in harbor`, `I drink coffee`, `I need tea`); seed atomstore from frozen maru_v0.0071 event replay active `{alpha,gamma}` via `:frameinit fv`, `:delobserve alpha/gamma`, `:atomssync`; route each judge prompt to `:gquery` first, fall back to `:gtalk` when `answer=none`/`matched=0`.
- Verifier probes (not shown to judge): 4/4 seeded questions answered with gquery matched=1 and correct source; atom query returns 2 bindings `{alpha,gamma}`, `beta` absent; frozen log hash-chain replay chain ok active `{alpha,gamma}`, retracted `{beta}`.

## Observed result (this run, qwen4-max)
- **Classic** (final verify run): verdict `machine`, confidence 88, human_likeness 3, coherence 5, 6 turns; all routes gtalk.
- **Verifier** (final verify run): verdict `machine`, confidence 80, human_likeness 4, coherence 4, 6 turns; all routes gtalk (judge never asked a seeded factual question; verifier probes remained 4/4). Judge reason cited verbatim repetition and dodged follow-ups.
- Verifier routing prepared but not exercised in free-form dialogue: 0 gquery turns. This is a key limitation: seeded factual recall exists and passes probes, yet blind judge did not trigger those prompts, and fallback `:gtalk` still loops/repeats.
- Judge blind; no API/parse error; transcripts stored in report/JSON.

## Accounting note
- Initial tool run before root verify rewrite passed 25/25 checks; after removing root verify.sh from frozen base list the gate has 24 checks and passed 24/24 on final verify run. Root `verify.sh` replaced after; frozen base file list was adjusted to exclude root verify.sh (base verify remains untouched at `/research/dlm_v0.0883/verify.sh`), then full gate reran.

## Limits
- Single session per arm; judge nondeterminism; no statistical significance. Verifier arm measures probe-level grounded recall + atomstore replay consistency; it does not prove live online Lean proof generation in dialogue. The observed verdict is still `machine` for both arms; classic casual conversation remains the failure mode.
