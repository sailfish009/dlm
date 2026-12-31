# dlm_v0.0897 — failed-Turing root-cause fixes: guide-profile state activation + nc keyword/single-intent fixes + unified duplicate/correction state

## Scope
- Base: `dlm_v0.0896` frozen; native changes:
  - `src/dlm/neurosym_chat.l`:
    - `coldcoffee?` now requires actual coffee/mug/brew/drink/cup token (`cold` alone no longer triggers the cold-coffee reply);
    - `clock?` requires explicit time-question phrases (`what time`, `time there`, `time now`, `local time`, `current time`);
    - `nc-social` returns first matched part instead of concatenating all matched parts.
  - `channel_guide.lst`: loads `dialogue_state.l` after `neurosym_chat.l`, and new `unified_router.l` last — stateful session logic is now active in guide/DM/Turing profile.
  - `src/dlm/unified_router.l`: `:rtalk` wrapper records turns/duplicates/corrections, calls `wl-talk` (DM/proof → web dlp → hybrid nc), suppresses verbatim recent responses with clarification alternative, `:rstatus` state report.
- Shell gate `G-DLM-TURING-FIX-0897` **59/59 CHECK PASS**, suite `V0897-DLM-TURING-FIX-ALL-PASS`, no Python.

## Deterministic fixes (native trace)
- Cold pizza prompt → no `cold coffee`/`dumped it`/`fresh cup` reply (previous self-trigger fixed; now generic fallback).
- Funny prompt → cat-jump response only; no `Seoul` clock injection and no stitched `ocean life` response.
- Repeated breakfast prompt → first `rtalk` answer; second returns `STATUS=dedup|FOCUS=unified|RESPONSE=I think I already covered that point. What would you like me to clarify?|route=dedup`, distinct from first.
- Correction prompt `wait coffee? i asked about the pizza` increments repairs; `:rstatus turns=6|repairs=1|dups=1|recent=5|...`.
- Web Turing QA still works: `FOCUS=web_learned|RESPONSE=The Turing test was designed by Alan Turing...`.

## Fresh adaptive blind Turing test (qwen4-max, 6 turns, fixed guide + web pairs)
- Observed: `machine`, confidence 96, **human_likeness 2**, **coherence 3**, 6 turns.
- Improvements vs v0.0896 weblearned: coherence 2→3; no cold-coffee self-trigger; no Seoul/ocean multi-topic stitched line.
- Remaining failures from judge: generic aphorism to cold/reheat question; book answer to movie question; duplicate-guard clarification line itself repeated verbatim twice (`I think I already covered that point...`); missing coverage for movie/topping/fish follow-ups. The dedup guard prevented identical DM responses but became a new repeated template.

## Limits
- This increment fixes specific root causes (profile mismatch, keyword self-trigger, multi-part nc-social, verbatim duplicate) and validates them deterministically; adaptive Turing remains negative because fallback coverage/realization and dedup alternative variation are still weak. Next fixes: rotating/natural dedup alternatives, movie/topic coverage, user correction propagation into DM store/eventstore.
