# dlm_v0.0885 — native Maru event-sourced atomstore (no Python in event/replay/verification path)

## Scope
- Base: `dlm_v0.0884` frozen; existing DLM source files unchanged. New native Maru file `src/dlm/eventstore.l`, added after `atoms.l` in `channel.lst` and `channel_grammar.lst`.
- Gate `G-DLM-NATIVE-EVENTSTORE-0885`, suite `V0885-DLM-NATIVE-EVENTSTORE-ALL-PASS`, implemented in shell `verify.sh` with no Python invocation.
- Frozen native runtime `/research/maru_v0.0034/runtime/maru-socket` sha256 `ad48cdf8…2152f`.

## Native eventstore definitions
- Canonical body: `seq|op|fact:<key>|<key>|<value>|native-maru-0885|<cert>`
- `cert = sha256("fact:<key>|<key>|<value>")`
- `event_hash = sha256(prev_hash || body)`; genesis = 64 zeros.
- Hash primitive: Maru `mb-bsha-byte` (BearSSL SHA-256). Observation: `mb-sha256-byte` crashes for input length >=16 on this runtime (tested with 16-byte zero input; `mb-bsha-byte` matches `sha256sum` for 22-byte input), so eventstore uses BearSSL path.
- Commands: `:esreset`, `:esappend`, `:esverify`, `:esreplay`, `:esactive`, `:esretracted`, `:esstatus`, `:essave`, `:esload`, `:estamper`, `:essync`.
- `:essync` writes replay active/retracted keys into `*del-facts*`/`*del-retracted*`, then existing `:frameinit`, `:atomssync`, `:aquery`, `:astatus` operate on native replay state.

## Gate result
- Native Maru trace (timeout 120, single agent):
  - append alpha/beta/gamma → hash chain h1/h2/h3 verified `esverify ok|3|h3`
  - replay active 3 (`alpha,beta,gamma`), retracted 0; save/load/verify preserves h3
  - append retract beta → h4, verify ok 4; active 2 (`alpha,gamma`), retracted 1 (`beta`)
  - `:essync`; `:frameinit f0` → `f0|2|1`; `:atomssync` → `f0|2|1|3`; `:aquery` returns 2 bindings `fact_gamma/gamma` and `fact_alpha/alpha`; `:astatus` `3|2|0|0|0`
  - save/load 4-event log; `:estamper 2` then `:esverify` → `esverify error|event_hash_at_2`; `:esstatus seq=4|active=2|retracted=1|last=h4`
- Independent shell `sha256sum` oracle recomputed certs and chain h1..h4; saved log has 4 lines with exact first/last canonical lines; all checks PASS.
- Maru runtime and base DLM source hashes frozen; no Python invoked by gate. Manifest/report in `out/native_eventstore_0885_{manifest,report}.txt`; root report copy assigned.

## Limits
- Hash algorithm is SHA-256 via BearSSL `mb-bsha-byte`; `mb-sha256-byte` length>=16 crash is an observed Maru v0.0034 runtime issue, not patched here.
- Eventstore supports promote/retract and sync; `:esload` trusts file format and verify reclaims chain; no concurrency/multi-writer locking, no online Lean checker invocation in this increment. Turing verdicts remain separate.
