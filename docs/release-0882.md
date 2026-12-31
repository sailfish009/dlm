# DLM v0.0882 — AtomSpace Frame/ChangeSet-style counterfactual frames + conflict-checked merge over event-sourced atomstore

Base `dlm_v0.0881`; ledger starts with v0881 262-record prefix; grammar profile 15 files unchanged; reference trees untouched; v0.0879/0880/0881 files/event log frozen; no S1/model answers; no `.safetensors`.

## What was built

- Detached counterfactual frames over frozen atomstore event log (`data/atomstore_events_0879.jsonl`, base root `a9d692a1…`):
  - overlay events continue `seq` from 33 and chain `prev_hash` from the base final root; base event log bytes remain untouched.
  - `F1_retract_physician`: retract `rule:lex_physician_doctor`.
  - `F2_revise_jazz_no`: retract + promote `fact:like_jazz` with value `"no"` (revision).
  - `F3_merge_F1_F2`: merge of disjoint compatible overlays (re-chained from base root).
  - `F4_revise_jazz_yes`: contradictory revision of `fact:like_jazz` value `"yes"`, used for conflict audit.
- Frame merge audit:
  - F1+F2: compatible (`common_touched=[]`) → merged frame F3.
  - F2+F4: rejected, `atom_conflict:fact:like_jazz`; `unsound_merge_accepted=0`.
- Frame replay/active counts and invalidated conclusions verified via replay over base+overlay events.
- DLM frame evaluation: active facts/rules from each frame loaded into DLM; probes phenotype/jazz/controls run.

## Observed results

| frame | active atoms | invalidated conclusions | root |
|---|---:|---|---|
| base | 35 | none | `a9d692a1…` |
| F1 retract physician rule | 33 | `conclusion:physician_question` | `4c686aa6…` |
| F2 revise jazz fact to no | 35 | none | `009f09c3…` |
| F3 merge F1+F2 | 33 | `conclusion:physician_question` | `319d5230…` |

- Frame roots all distinct; every overlay chain valid and parented to base root; base event log SHA unchanged.
- DLM probes:
  - base: physician no asserted, jazz yes asserted, controls (`book_anglerfish`, `book_submarine`, `breakfast`, `human`) all true.
  - F1: physician no assertion disappears (rule retracted), jazz yes remains, controls true.
  - F2: physician no remains, jazz returns `No - I do not like jazz.` (fact revised), controls true.
  - F3 merged: physician no assertion absent, jazz returns no, controls true.
  - rejected F4/F2 conflict not merged (`unsound_merge_accepted=0`).

Gate `G-DLM-COUNTERFACTUAL-FRAMES-0882`: **31/31 PASS**; ledger **269 records**; ledger SHA `4611bd3ebaf507f7516e986773b3815c09a2fcaff1d438ea355890e80f20a301`; manifest `1a45087ba24e27f2182376152fd195695964813caeea250171894068445efc59`.

## Honest scope and limits

- Frames are detached in-memory/JSON summaries reconstructed deterministically from the frozen base log; they are not yet persisted as separate frame files in the Maru runtime.
- Conflict detection covers atoms touched by both frames with different final `(status,payload)`; same-atom compatible merges and context/guard-sensitive conflict resolution are not yet handled.
- Only 2 counterfactual mutations (one rule retraction, one fact revision) + 1 merge + 1 conflict tested; not a general multi-frame planner.
- Frame merge is host-side; DLM receives active facts/rules via TSV/commands.
- No LLM judge/adaptive Turing; deterministic frame/replay/DLM audit.
- Prereg deviation: none.

## Files

- `tools/run_frames_0882.py`
- `out/counterfactual_frames_0882_report.txt`, `out/counterfactual_frames_0882.json`, `out/counterfactual_frames_0882_manifest.json`, `out/counterfactual_frames_0882_audit.json`
- prereg: `00-prereg-0882.sh/.out/.sha256`
- root copies: `/research/dlm_counterfactual_frames_0882_report.txt`, `/research/dlm_counterfactual_frames_0882.json`, `/research/dlm_dialogue_timeseries_0882.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0882
./verify.sh
# G-DLM-COUNTERFACTUAL-FRAMES-0882 PASS
# V0882-AGENT-ALL-PASS
```
