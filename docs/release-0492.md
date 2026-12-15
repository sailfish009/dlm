# Release 0.0492 — warrant chains over a stable key, and a gate-hygiene guard

## What 0.0491 left open
`admit-rule` could finally certify a rule whose proof needs another learned rule. Two questions
followed: how deep can that chaining go, and does the record survive retraction? 0.0490 stored the
tier by **rule position**, so `retract-rule` shifted the indices and the whole table was thrown
away. That is the same fragility as the `(given id)` shift recorded in 0.0485.

## Changes
- `pv-warrant` entries are now `(rule tier dependent-rules)`. Lookup is by structural equality on
  the rule, so retraction no longer invalidates anything.
- `warrant-depth` — `base` is 0, `chained` is `1 + max(depth of dependencies)`, with a bound of 16
  for defence against a cyclic record.
- `certify-warrant` maps the proof's rule indices back to rule expressions (`dep-rules`), excluding
  the candidate itself.
- `retract-rule` no longer clears the table; `k-load` still does.
- `warrant-of` (by index) is kept as a thin wrapper so the 0.0491 gate surface still works.

## Measured (exploratory — the prereg file was written after these ran)
Corpus: nine-node chain, rules `grandparent`, `gg = grandparent∘grandparent`, `ggg = gg∘gg`.

    (admit-rule grandparent) -> (accept 7)   tier base     depth 0
    (admit-rule gg)          -> (accept 5)   tier chained  depth 1
    (admit-rule ggg)         -> (accept 1)   tier chained  depth 2
    (retract-rule grandparent) -> tiers (chained chained 3)   ; records survive

Confirmation arm on a different corpus (five-node chain): `grandparent` base depth 0, `gg` chained
depth 1, `ggg` **rejected vacuous** — the chain is too short for a third layer. So the depth figure
tracks the theory's actual length, not the bookkeeping.

## The kernel defect found on the way
0.0491 passed the outer substitution into the rule unification so that node substitutions stay
complete for `p-proof-check`. That broke the case where one rule appears **twice in the same body**:
the second occurrence found its variables already bound. The fix unifies against a fresh
substitution and then **merges** the outer one into the node's record:

    s0 = unify(head, goal, (l-subst ()))
    sm = subst( inner-pairs ++ outer-pairs )

With this, nested non-ground goals work to depth 3: `ggg(a,i)` proves and `p-proof-check` accepts it.

## Gate hygiene — three releases of damage
0.0489, 0.0491 and 0.0492 each edited `verify_agent.sh` by splicing a block, and each time the edit
either deleted neighbouring gates (0489: ten gates, suite still exited 0) or left a duplicate
(0491 shipped with `G-DUP` and `G-WARRANT` twice; 0492 reached three copies of `G-DUP`).

Two observations from this:
- A gate **name-set** diff does not catch duplicates, and neither does a gate **count** when an
  addition and a loss cancel. `V0491` printed `PASS` while running duplicated blocks.
- Nothing in the suite was looking at the suite.

0.0492 adds `G-UNIQUE`: it greps its own file for duplicate `G-…` names and fails before any gate
runs. `verify_agent.sh` was then rebuilt from 0.0490's clean copy rather than patched again.
0.0491's shipped file keeps its duplicates; every gate in it passed, so its verdict stands.

## Gates
Agent suite 48 unique (0.0490's 47 plus `G-UNIQUE`). `V0492-ALL-PASS`, `V0492-TLS-ALL-PASS`,
`V0492-SECRETS-ALL-PASS`, self-host fixed point at generation 1.

## Next
`audit?` still is not wired into admission; the warrant record now gives it something to compare
against — "this rule was admitted through proofs that use learned rules, and those rules are now
retracted" is a state the record can detect but nothing currently reports.
