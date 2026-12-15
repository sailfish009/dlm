# dlm 0.0447 — prohibition closure, persistence, and a `cond` dispatch

Four defects found in the 0.0446 review are fixed. Each fix has a gate whose
control arm is exercised in the same run.

## D1 — vacuous query (`has` is 2-arity)
`(dlm 'has "alice" "can" "write")` calls the legacy 2-argument `has`, which looks
up `(atom alice ("can" "write"))` and therefore always returns `()`. The
prohibition checks now use the general form `(dlm 'holds "can" "alice" "write" "report")`,
and G-NEG asserts both arms: control `true`, treatment `()`.

## D2 — rule-mediated circumvention
`ingest-checked` compared only the turn's direct facts against `pv-negs`, so a
rule sentence could derive a forbidden atom. Admission now builds the trial
closure `l-close(all-facts + fs, all-rules + rs)` and rejects when any atom in
`new-atoms(trial, base)` conflicts.

    t0 "no one can write report"                      -> ingested prohibitions 3
    t1 "alice can read report"                        -> ingested facts 1
    t2 "if someone can read report then someone can write report"
                                                      -> reject conflict (atom can (alice write report))
    (dlm 'holds "can" "alice" "write" "report")       -> ()

## D3 — prohibitions stopped at the session boundary
`ingest-dry` now expands `neg` turns itself, and `ingest` records every accepted
sentence — prohibitions included — in `pv-sentences`. `k-load` clears `pv-negs`
before replay, so replay reconstructs the prohibition list in dialogue order.

    session A: neg + "bob can read report" -> saved
    session B: load -> (loaded rules 0 sentences 2 atoms 1), prohibitions 3
               "carol can write report" -> reject conflict
               (dlm 'holds "can" "carol" "write" "report") -> ()

## D4 — two admission paths
`admit-rule` checked only the fixed six-atom `pv-prohibited`; it now also treats
`first-conflict-atom` over `pv-negs` as a counterexample. The fixed set and the
dialogue-derived set remain separate sources; both are consulted. G-ADMIT is
unchanged (9->11, 11->9, 9->11).

## Dispatch
The nested `(if ...)` chain became `cond`, removing the trailing-paren
adjustment that every new branch previously required.

## Gates
`verify_agent.sh` now runs 14 gates, adding G-NEG (with an OFF control),
G-NEG-RULE, and G-NEG-PERSIST. Full suite: `V0447-ALL-PASS`.

## Boundaries
`pv-negs` is derived state, never serialised directly; it is rebuilt from stored
sentences, so a parser change that stops recognising a stored `neg` sentence
surfaces as a missing prohibition on reload. `has` remains the legacy 2-arity
query and is kept only for backward compatibility.
