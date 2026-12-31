# dlm_v0.0886 — eventstore-backed grounded dialogue policy in native Maru

## Scope
- Base: `dlm_v0.0885` frozen; untouched source files hashed against base.
- Native Maru changes only:
  - `src/dlm/eventstore.l`: added `es-replay-pairs` and pair-put/remove helpers.
  - `src/dlm/grammar_dialogue.l`: `*gd-strict-proof*` (default true); `gd-sync-events` rebuilds grammar events from native eventstore active pairs; `gd-remember-cmd` appends a promote event; `gd-query-cmd` syncs and returns `answer=abstain` for unmatched yes/no; added `:gretract` (append retract event + resync), `:gstrict on|off`.
  - New `src/dlm/grounded_dialogue.l` loaded last in `channel_grammar.lst`: overrides `:gtalk`/`:gtalkv` (the previous loader order had `neurosym_chat.l` overriding `:gtalk`; grounded policy must load last) so declarative sentences append native events, factual questions answer only from eventstore-backed grammar events, unmatched strict questions return `kind=abstain`, and non-strict mode falls back to `nc-talk`.
- Gate `G-DLM-GROUNDED-DIALOGUE-0886` in shell `verify.sh` (no Python); suite `V0886-DLM-GROUNDED-DIALOGUE-ALL-PASS`; all 41 checks PASS.

## Trace result
- `:gremember I like cobalt.` / `:gremember I drink coffee.` append native events; `:esverify ok|2|h2`, active `i like cobalt,i drink coffee`.
- `:gtalk What do I like?` → `kind=answer|answer=cobalt|matched=1|source=i like cobalt`.
- `:gtalk Where do I live?` → `kind=abstain|answer=I cannot verify that from the active event store.`
- `:gquery What do I need?` → `answer=none|matched=0`.
- `:gtalk What do I drink?` → answer `coffee`.
- `:gretract I like cobalt.` appends retract event; `:esverify ok|3|h3`; subsequent `:gtalk What do I like?` → abstain; `:gquery What do I like?` → `answer=none|matched=0`.
- Reassert `:gremember I like cobalt.` appends promote event; `:esverify ok|4|h4`; `:gtalk What do I like?` → answer cobalt; active `i drink coffee,i like cobalt`; retracted `0|none`; `esstatus seq=4|active=2|retracted=0|last=h4`.
- `:gstrict off` + `:gtalk What do I need?` falls back to `neural_chat` answer.
- Independent shell `sha256sum` oracle recomputed the 4-event hash chain h1..h4; native output matches.

## Limits
- Eventstore events store normalized sentence as key and original sentence as value; grammar query matching remains SVO/parse-based and supports the seeded fact forms. Strict mode abstains on unmatched questions; non-strict mode preserves prior fallback. No Lean checker invocation online yet; native eventstore is the trusted state/replay layer, and future Lean trace checker can consume this log. Gate PASS certifies grounded policy behavior, not Turing humanness.
