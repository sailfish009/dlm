# Release 0.0494 — a policy switch for evidence loss: mark or withdraw

## The question 0.0493 left open
0.0493 could report that a rule lost its evidence. It did nothing about it. Two defensible policies
existed, and 0.0448 had already established the pattern for exactly this kind of fork (`reject` vs
`revise` when a prohibition arrives late). This release makes the same fork explicit:

- **mode 0 (default)** — keep the rule, report it as stale.
- **mode 1** — withdraw the rule from the theory and record it in `pv-withdrawn`.

## Implementation
- `pv-warrant-mode`, `pv-withdrawn`, `(dlm 'warrant-mode [, N])`, `(dlm 'withdrawn)`.
- `warrant-cascade` runs to a fixed point, bound 16, so a rule that loses its basis *because* another
  rule was just withdrawn is handled in the same pass.
- Removal is by **content equality** on the rule (`drop-rule-by-val`), not by position. The 0.0490
  defect and the 0.0493 design change both came from positional keys; this release does not repeat it.

## Measured
Kernel reset between arms; facts `a-b b-c c-d d-e`, rule `grandparent`, then `gg` on top of it.

| | mode 0 | mode 1 |
|---|---|---|
| admit grandparent | accept 3 | accept 3 |
| admit gg | — | accept 1 |
| `(dlm 'retract "a" "b")` | ok facts 3 | ok facts 3 |
| rules after | **3** | **2** |
| `(dlm 'withdrawn)` length | 0 | **2** |
| `(dlm 'stale)` | `fact` | `()` |

Mode 1 withdraws `gg` as well as `grandparent`: the cascade ran twice and stopped, leaving the two
base rules.

## Where this policy can be wrong — measured limitation, not a guess
The record is a **snapshot taken at admission**. If the retracted fact can be rederived by another
route, the rule's evidence is effectively intact but the warrant record does not notice, so mode 1
withdraws a rule that still had support. The direction of that error is over-withdrawal. I did not
measure how often it happens; the corpus here has a single derivation path per fact.

## Gates
`G-WITHDRAW`: both modes, both counts, the stale verdict in each, and the cascade reaching exactly
the two base rules. Agent suite 50. `V0494-ALL-PASS`, `V0494-TLS-ALL-PASS`,
`V0494-SECRETS-ALL-PASS`, `V0494-LANG-ALL-PASS`, self-host fixed point at generation 1.

## Next
The over-withdrawal case is the obvious falsifier: build a corpus where a retracted fact is
rederivable, and check whether mode 1 keeps a rule it should have kept. That is a measurement with a
predicted sign, which makes it worth pre-registering rather than discovering.
