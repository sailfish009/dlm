# Release 0.0493 — warrant staleness, and a measured negative on admission-time audit

## The question
0.0492 gave the warrant record a stable key and a depth. That makes a new state visible: a rule that
is still in the theory while the evidence it was admitted on is gone. 0.0493 asks whether the record
can report that, and whether the 0.0486 audit should now gate admission.

## Negative result first
`audit-strict` at admission is **powerless** on this corpus: every fact in the store comes from an
observation, so every certificate passes.

    ST-AUDIT-WIDE   ok        ; full observed set
    ST-AUDIT-NARROW rejected  ; control: narrow the set and it fires

The audit works; its verdict at admission is constant. So it is **not wired into `admit-rule`**.
A gate that always passes is decoration, and 0483 already showed what happens when a selector is
adopted before its discriminating power is measured.

## What was built
- Warrant entries carry the fact **atoms** their certificate used, in addition to rule dependencies.
- `warrant-stale-why` returns `rule` when a dependency rule is gone, `fact` when a certificate atom
  is gone from the store, and `()` otherwise.
- `(dlm 'stale)` returns `(rule reason)` pairs.
- Reporting only: nothing is removed from the theory.

Measured, two arms resetting the kernel between them:

    admit grandparent; stale -> ()                          ; nothing missing
    (dlm 'retract "a" "b")                                  ; a fact its proof used
    stale -> ((<grandparent rule> fact))

    admit grandparent; admit gg; stale -> ()                 ; dependencies present
    (retract-rule 'grandparent)
    stale -> ((<gg rule> rule)); rules still 3               ; reported, not deleted

## Design change, disclosed
The first implementation stored fact **ids**. `dlm 'retract` rebuilds the fact table from position,
so `f0` after a retraction refers to a different fact and every id still "exists" — the staleness
check returned `()` for a vanished premise. The fix stores the fact **atoms**. This is the same
fault line as 0.0485's `(given id)` shift, and it takes the same remedy as 0.0492's warrant key:
key on content, not on position.

## Defects during the release
- D1/D2: two forward references (`all-rules-present`, `ids->atoms`) — Maru resolves names at
  definition time, so helper order is part of the contract, not a style choice.
- D3: `l-fact-by-id` does not exist; the function is `p-fact-by-id` in `proof.l`. I used a name I
  assumed instead of one I checked.

## Gates
`G-STALE` added: both arms, the reason tags, the rule count after reporting, and the audit's
wide/narrow pair recorded as a **negative** expectation. Agent suite 49. `V0493-ALL-PASS`,
`V0493-TLS-ALL-PASS`, `V0493-SECRETS-ALL-PASS`, `V0493-LANG-ALL-PASS`, self-host fixed point.

## Next
Staleness is now observable but nothing acts on it. The natural next step is a dialogue-level
decision: when an utterance retracts a fact, should the rules whose warrant depended on it be
withdrawn, or marked and kept? That is a policy question with a measurable difference, and it
mirrors the 0448 reverse-order prohibition mode (`reject` vs `revise`).
