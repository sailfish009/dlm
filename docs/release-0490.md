# Release 0.0490 — warrant tier, and a measured incompleteness in proof search

## What was attempted
0.0485 separated *derivability / kernel soundness / warrant* for **facts**. This release asks the
same question for **rules**: when `admit-rule` accepts a rule, does its certifying proof rest on
the base theory alone, or does it need other *learned* rules?

The proof tree already supports the question: `(pr i …)` in `proof.l` carries `i`, which
`p-build-rule-index` assigns as a **global** rule index, so a proof can be classified by which
rules it used.

## What was built
- `agent.l`: `p-rule-deps` (rule indices in a proof), `p-tier` (base / chained / invalid),
  `certify-warrant` (certificate + tier), `pv-warrant` (index, tier) table, `warrant-of`,
  and `(dlm 'warrant)`.
- `admit-rule` records the tier on acceptance. The return shape `(accept N)` / `(reject …)` is
  unchanged, so no existing gate moves.
- `retract-rule` and `k-load` clear the table: tiers are positional indices, and retraction shifts
  them. This is the same family as the `(given id)` shift recorded in 0.0485.

## Measured result
    (admit-rule grandparent)          -> (accept 3)      tier of index 2 = base
    (admit-rule gg)                   -> (reject no-certificate)

`gg(X,Z) <- grandparent(X,Y), grandparent(Y,Z)` is **in the closure** (`WR-IN-CLOSURE true`) and
**not provable** (`WR-PROVABLE no-match`). On the fixed corpus the closure holds 18 atoms and 17
are provable; `(atom gg (a e))` is the only gap.

Root cause, by inspection of `src/dlm/proof.l:163-181`: the *body* branch splits on
`l-ground-atom?`. The ground branch goes to goal mode, which searches facts **and** rules. The
non-ground branch iterates only over `facts`, so a body goal whose predicate has no facts — a
derived predicate such as `grandparent` — can never be proved. `ancestor` recursion escapes this
because the preceding `parent` goal binds the variable through the fact unification before the
recursive goal is reached.

So the `chained` tier is unreachable **because proof search is incomplete relative to the
closure**, and `admit-rule` therefore cannot ever certify a second-layer learned rule. That is a
structural ceiling on the learning loop, and until now no gate compared closure membership with
provability.

## Pre-registration outcome
- P1 base tier: **SUPPORTED**.
- P2 chained tier: **REJECTED** — the candidate is refused at certification, and the reason is the
  kernel defect above rather than the tier computation.
- P3 negative control: **REJECTED by design** — the candidate never certifies, so the
  "remove the learned rule" arm cannot be constructed. The gap measurement replaces it.
- P6 (added after measurement, disclosed): the gap is quantified and pinned by `G-WARRANT`.

## Gates
- New `G-WARRANT`: tier recorded as `base`, `(reject no-certificate)` for the chained candidate,
  `WR-IN-CLOSURE true` with `WR-PROVABLE no-match` in the same run (the gap is asserted, not
  hidden), and the table emptied by retraction. Agent suite 46 → 47.
- `V0490-ALL-PASS`, `V0490-TLS-ALL-PASS`, `V0490-SECRETS-ALL-PASS`, self-host fixed point gen 1.

## Defects during the release (recorded)
- D1: `p-tier` was first placed in `audit.l`. Paths that load `agent.l` without `audit.l` (the TLS
  suite and the labeler) then died on an undefined symbol — `V0490-MODEL FAIL`, TLS exit 1. Moved
  into `agent.l` and made self-contained. My placement error, not a language issue.
- D2: tiers are stored by rule index; `retract-rule` renumbers. The table is now cleared on
  retraction rather than left stale.

## Next
The obvious follow-on is to make the non-ground body branch search rules as well, and to gate
`|closure| == |provable|` on a corpus rather than on one hand-built example. That changes the proof
search used by every existing certificate, so it needs its own pre-registration and full
re-measurement.
