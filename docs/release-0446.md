# dlm 0.0446 — dialogue-derived prohibitions

## Change
A negative utterance ("no one can write report") is expanded by `ds-negs` into
grounded prohibitions and stored in `pv-negs`. Fact admission then runs
`first-conflict` against that list, so a sentence that contradicts something the
dialogue forbade is rejected with `(reject conflict <atom>)` instead of being
admitted. `pv-negs-on` selects the gate; `0` reproduces 0.0445 behaviour.

Surface: `(dlm 'negs)` returns the prohibition list, `(dlm 'negs-mode N)` sets the
gate. `ingest` is routed through the new `ingest-checked`.

## Gate G-NEG (verify_agent.sh)
Control arm (`negs-mode 0`) admits the conflicting fact; treatment arm
(`negs-mode 1`) rejects it and still admits an unrelated fact.

    OFF: (ingested t1 facts 1 rules 0 atoms 1)
    ON : (reject conflict (atom can (alice write report)))
    ON : (ingested t2 facts 1 rules 0 atoms 1)   ; unrelated fact unaffected

`N-ON-HAS ()` confirms the rejected atom is not derivable.

## Scope
The prohibition set is per-session state; it is not persisted by `save`/`load`.
Prohibitions come only from `neg`-form sentences the parser recognises, so the
gate cannot fire on vocabulary the language layer cannot read.

## Pre-registration
`00-prereg-0446.sh` fixes the three support conditions before measurement
(ON rejects, ON admits unrelated, OFF admits). All three hold; no threshold was
adjusted.

Full suite: `V0446-ALL-PASS`.
