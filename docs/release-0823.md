# DLM v0.0823 — neurosym Q16 no-repeat action policy integrated into DLM dialogue

Base: `dlm_v0.0822`; reference untouched. Core channel 10 files / 2500 lines
byte-identical to v0822; grammar profile extended 14 -> 15 files by adding
`src/dlm/neurosym_chat.l` last (overrides `:gtalk`); optional neural proof
profile remains separate and is not loaded by Turing.

## Integration
- Ported the neurosym v0106 **Q16 history-conditioned action policy head**
  (3->10 tanh->1 logit, features `priority, is_fallback, is_last`) into DLM
  profile `neurosym_chat.l`; response-variant selection uses Q16 action
  scoring with `is_last` + answer/line recent-history guards to avoid
  repeating identical responses.
- Added cumulative intent-mask state (`*nc-intent-mask*`) and multi-turn
  slot memory (`food/drink/media/laugh/dentist/context`) updated from any
  user prompt; controller composes multi-intent responses (arithmetic +
  activity/color, coffee style+buzz+home/mug, cooking/repeat handling,
  city+raining, smell/fish/song/book follow-ups, explicit word reversal) and
  preserves recall/event/weather/blue-echo/arithmetic/prime legacy paths.
- Core files untouched; grammar profile now 15 files (last
  `neurosym_chat.l`); deterministic gate `G-DLM-NEURO-CHAT-0823` **24/24 PASS**.

## Turing result (fresh run, recorded)
- 8 turns, 42.24 s, manifest
  `7811da9f2d361bb1363c491c488193ab77e5d877f9ffb8d0d7e421634739c73b`,
  coverage 0/8.
- verdict **machine 96**, human_likeness **2**, **coherence 5**
  (v0822: coherence 3; v0818: coherence 4).
- Judge credited fluent small talk and plausible breakfast/coffee/weather
  exchanges, while flagging generic deflections on concrete specifics
  (coffee beans/roast/brand, local time, street food) and mirrored
  question-back endings.

## Interpretation
This is a partial integration gain: neurosym Q16 action-policy/history
controller works inside the DLM grammar profile, deterministic gate 24/24,
and fresh Turing **coherence improved 3 -> 5** while verdict remains machine
(human_likeness 2) because concrete open-domain facts/opinions still fall
to generic deflections. Coverage remains 0/8 (closed-world cache exact match).
