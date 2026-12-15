# Release 0.0491 — proof search reaches derived predicates in body position

## The defect, restated
0.0490 measured that `admit-rule` can never certify a second-layer rule, and located the cause in
`src/dlm/proof.l`: the body branch splits on `l-ground-atom?`, sending ground goals to goal mode
(facts **and** rules) and non-ground goals to a loop over `facts` only. A body goal whose predicate
has no facts — any derived predicate — therefore could not be proved. Re-measured on a corpus of
distinct rule variables: 17 of 18 closure atoms provable, the gap being `(atom gg (a e))`.

## Change
The non-ground body branch, after its fact loop fails, now also tries rule unification:

    (l-unify-atom (l-head r) g sub)          ; outer substitution carried in
      → prove the rule's body → prove the remaining body goals
      → child list = (cons <rule node> rest)

Three properties matter and each was measured separately:
- **Cache is not used.** `p-goal-cache` keys on the goal atom; caching a goal that still contains
  variables makes a proof reusable under a different binding, which is unsound. The rule search
  here stores nothing.
- **Outer substitution is threaded in.** Starting the unification from an empty substitution drops
  the enclosing rule's bindings from the node, and `p-proof-check` then cannot match the node's own
  head against the goal it claims to prove — the search succeeds while the certificate fails.
- **The child list holds the rule node, not its children.** A rule proves one body goal; its proof
  is one node. Flattening its children into the parent breaks the plan walker.

## Measured result
| | 0.0490 | 0.0491 |
|---|---|---|
| closure atoms provable | 17 / 18 | **18 / 18** |
| `deduce-proved gg(a,e)` | `(no-match)` | `(ok certified)` |
| `admit-rule gg` | `(reject no-certificate)` | `(accept 1)` |
| warrant tier of that rule | unreachable | **chained** |
| `*steps*`, ancestor corpus | 41 | 41 |
| `*steps*`, all 14 closure atoms | 30 | 30 |

The cost is zero on these corpora: the new branch only runs where the old code failed.

Both warrant tiers are now reachable and recorded — `((2 base) (3 chained))` — so `admit-rule` can
finally admit a rule whose certificate depends on an earlier learned rule, and say so.

## Pre-registration outcome
P1 completeness 18/18 **SUPPORTED**; P2 soundness (`p-proof-check` passes) **SUPPORTED**;
P3 no regression (49 agent gates, offline, TLS, self-host, secrets) **SUPPORTED**, with equal step
counts; P4 chained tier **SUPPORTED**.

## Defects during the release (recorded)
- D1 (most important): the first corpus shared rule-variable objects between rules. Maru compares
  variables by value, so `(list 'var 'w)` used in two rules makes two distinct variables collapse.
  That fixture error kept the reading at 17/18 even after the fix and nearly produced the wrong
  conclusion that no kernel defect existed. With unique variables the trees separate cleanly:
  0.0490 = 17/18, 0.0491 = 18/18. A fixture error and a kernel defect are different things.
- D2: the rule branch unified against an empty substitution, so node substitutions lost the outer
  bindings and `p-proof-check` failed while the search itself succeeded. Search success and
  certificate validity are separate conditions.
- D3: children were flattened instead of wrapped in a rule node; the plan walker rejected the
  proof.
- D4: `verify_agent.sh` carried **two** `G-COMPACT` blocks — the 0.0489 edit replaced only one.
  Both ran, and the stale one's FAIL decided the exit code. Removed. A gate suite can contain the
  same gate twice, and the later verdict silently wins.

## Gates
Agent suite 47 → 49 (new checks inside `G-WARRANT`, and `G-COMPACT` rebased to the previous
version with "additions only" for `proof.l`). `V0491-ALL-PASS`, `V0491-TLS-ALL-PASS`,
`V0491-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
