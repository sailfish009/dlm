# dlm_v0.0893 — proof-carrying experience promotion kernel adapted to DLM four-stage route

## Scope
- Base: `dlm_v0.0892` frozen except native `experience_router.l` (xp-sync now applies only approved `rule:*` events from eventstore, while preserving base token-rule snapshot) and `channel_guide.lst` (loads `experience_kernel.l` last). New `src/dlm/experience_kernel.l`.
- Shell gate `G-DLM-PROOF-EXPERIENCE-0893` **59/59 CHECK PASS** (Python 없음), suite `V0893-DLM-PROOF-EXPERIENCE-ALL-PASS`.
- This adapts verification rigor to DLM structure: witness → small trusted checker → certificate → conflict/witness rejection → retraction invalidates dependent rules; no LLVM/Lean literal port.

## Native kernel
- `:xkwitness <kind> <key> <value>`: append native event `witness:<kind>:<key>`.
- `:xkpromote <kind> <key> <value>`: trusted checks:
  - valid kind (`lex|fact|real`), nonempty key/value;
  - active matching witness required (`missing_witness`, `witness_mismatch`);
  - rejects conflicting/duplicate active rule;
  - on PASS appends `rule:<kind>:<key>` and `cert:<kind>:<key>` where
    `cert = sha256("kind|key|value|witness:<kind>:<key>|value")`, then resyncs `:rtalk`.
- `:xkrevalidate`: checks all active rules against active witness + certificate; appends retract events for invalid rule AND its cert; resyncs route.
- `:xkstatus`: witnesses/rules/certs/rejected/lex/fact/real/events counts.
- `experience_router.l` xp-sync ignores raw unverified `lex:/fact:/real:` events and applies only `rule:*` events; base overlay token rules preserved via snapshot.

## Native trace result (single Maru agent)
- `:xkpromote lex medic doctor` before witness → `reject|missing_witness`; `:rtalk Are you a medic?` → abstain unsupported.
- Witness + promote `lex:medic→doctor` (events 1–3, cert1): `:rtalk Are you a medic?` → `STATUS=ok FOCUS=role VALUE=no RESPONSE=No - I am a local symbolic assistant program.`
- `:xkpromote lex medic quack` → `reject|witness_mismatch` (no event).
- Witness + promote `lex:meal→breakfast` (events 4–6, cert2): `What did you eat for your morning meal today?` → breakfast answer (`leftover pizza`).
- Witness + promote `fact:breakfast_today→pancakes` (events 7–9, cert3): `What did you have for breakfast?` → `VALUE=pancakes`.
- Witness + promote `real:greeting→Hey there, good to see you.` (events 10–12, cert4): `Hello` → learned realization.
- Retract witness `witness:lex:medic` (event 13) + `:xkrevalidate` → `checked=4|invalidated=1|lex=1|fact=1|real=1|certs=3`; appends retract rule event 14 + retract cert event 15.
- After invalidation: `Are you a medic?` reverts to abstain (`FOCUS=unsupported`); `Hello` still returns learned realization (unrelated rule unaffected). `xkstatus witnesses=3|rules=3|certs=3|rejected=2|lex=1|fact=1|real=1|events=15`; `esverify ok|15|h15`.
- Independent shell `sha256sum` oracle recomputed certs and the 15-event hash chain h1..h15; exact lines match.

## Meaning and limits
- Demonstrates the verification discipline requested: experiences enter the four-stage route only after witness+checker+certificate, false/conflicting candidates are rejected, and witness retraction propagates to dependent conversion rules while unrelated rules survive.
- Gate is deterministic native trace only; no judge/Turing score claimed in this version. `:xkpromote` fact override with witness is allowed as experience revision; future work can require explicit base-fact retraction policy and extend witness/cert schema to grammar/realization multi-slot rules.
