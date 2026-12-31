# dlm_v0.0891 — experience/axiom-driven four-stage NL→symbol→understanding→NL route (native Maru)

## Scope
- Base: `dlm_v0.0890` frozen; untouched source/Lean/data files hashed against base. New `src/dlm/experience_router.l` loaded last in `channel_guide.lst`; only DLM change plus channel guide entry.
- Shell gate `G-DLM-EXPERIENCE-FOURSTAGE-0891` (no Python); suite `V0891-DLM-EXPERIENCE-FOURSTAGE-ALL-PASS`; all **55 checks PASS**.

## Native experience router
- `:xpsnapshot` captures frozen base DM store; `:xpsync` rebuilds all four interface layers from native eventstore active pairs:
  1. **conversion lexicon**: `lex:<from>` → `<to>` synced into `*di-token-rules*`;
  2. **knowledge/fact store**: `fact:<key>` → `<value>` applied to DM store over base snapshot;
  3. **realization rules**: `real:<focus>` → template synced into `*xp-real-rules*`; applied to `RESPONSE` by FOCUS (supports `{VALUE}`);
  4. **feedback**: `feedback:<kind>:<key>` events counted/active.
- `:xplearn lex|fact|real <key> <value>` appends a native event and resyncs; `:xpretract lex|fact|real <key>` appends retract event and resyncs (restores base); `:xpfeed <kind> <key> <value>` appends feedback event; `:xpstatus` reports counts; final `:rtalk` uses learned conversion/fact/realization rules before fallback.

## Native trace result (all in one Maru agent)
- `:rtalk Are you a physician?` before learning → `STATUS=abstain FOCUS=unsupported` ("I don't have a symbolic answer for that yet.").
- Learn lex `physician`→`doctor` (event 1, h1): same prompt → `STATUS=ok FOCUS=role VALUE=no RESPONSE=No - I am a local symbolic assistant program.` (conversion + typed understanding).
- Retract lex (event 2, h2): prompt returns to `FOCUS=unsupported` abstain.
- Learn fact `breakfast_today`→`pancakes` (event 3, h3): “What did you have for breakfast?” → `VALUE=pancakes RESPONSE=I had pancakes for breakfast today.`
- Retract fact (event 4, h4): response restores base `leftover pizza`.
- Learn realization `greeting`→`Hey there, good to see you.` (event 5, h5): “Hello” → overridden `RESPONSE=Hey there, good to see you.`
- Retract realization (event 6, h6): restores `Hello. I am a local symbolic assistant.`
- Feedback `:xpfeed accept lex:physician doctor` (event 7, h7): `xpfeed ok|...|feedback=1`; `xpstatus lex=0|fact=0|real=0|feedback=1|events=7`; `esverify ok|7|h7`.
- Independent shell `sha256sum` oracle recomputed the full 7-event hash chain h1..h7; all exact lines match.

## Meaning
- This implements the requested four-stage knowledge path natively: conversion rules, facts, and realization rules all come from the same eventstore/axiom experience layer, and retraction removes/restores them across every stage. Feedback events append to the same log.
- Gate PASS certifies native four-stage experience/axiom/restoration/feedback mechanics; no Turing judge score is claimed in this version (Turing/fixed-script re-evaluation is the next measurement step).

## Limits
- Event log is in-memory in this gate; persistence exists via `:essave/:esload` (v0885) but is not exercised in this trace.
- `:xpsync` currently syncs token-level lex rules, DM store fact overrides, focus-keyed realization templates, and feedback counts; it does not yet learn arbitrary grammar/parse patterns or multi-slot realization schemas, nor invoke Lean online per rule (Lean frame certificate remains v0887 on-demand).
