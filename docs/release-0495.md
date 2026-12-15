# Release 0.0495 — the over-withdrawal prediction tested, and confirmed

## What was predicted
0.0494 said mode 1 could withdraw a rule whose evidence was still available, because the warrant is a
snapshot taken at admission. This release tests that with a corpus where a premise is **rederivable**
through another rule.

Corpus: `parent(x,y) parent(y,x) parent(y,z) parent(z,w) parent(w,q)` (labels avoid the 0.0450
prohibition atoms on `a..d`). Rule `R0: parent(X,Y) <- parent(Y,X)` makes `parent(x,y)` derivable
from `parent(y,x)`. Rule `GP: grandparent(X,Z) <- parent(X,Y), parent(Y,Z)`.

Two arms, kernel reset between them: A with `R0`, B without.

## Result — confirmed, with the sign predicted
| | arm A (rederivable) | arm B (not) |
|---|---|---|
| admissions | `(accept 15)`, `(accept 11)` | `(accept 5)`, `()` |
| after `retract "x" "y"`: `parent(x,y)` in closure | **true** | `()` |
| mode 1 withdrawn count | **1** | 1 |
| `grandparent(x,z)` in closure after | **`()`** | `()` |

Arm A kept the premise — `parent(x,y)` is still in the closure, derived by `R0` — and the policy
withdrew `GP` anyway, taking `grandparent(x,z)` out of the closure (44 atoms → 33). The two arms
make the **same** withdrawal decision while differing in whether the evidence survived, so the rule
cannot distinguish rederivable evidence from lost evidence.

## Why it happens
The warrant stores the atoms the certificate used, not whether those atoms remain derivable. A fact
that leaves `pv-pairs` and returns through a rule is invisible to the record.

## What this release does and does not do
- Does: fixes the observation in `G-REDERIVE`. The gate asserts the **defect** — both arms withdraw
  — so a future fix must change the expectations deliberately rather than silently.
- Does not: change the policy. Changing code in the same release whose prereg was about measuring the
  current behaviour would blur what was measured.

## Gates
`G-REDERIVE` added (arms A and B, the closure membership before and after, the withdrawn counts).
Agent suite 51. `V0495-ALL-PASS`, `V0495-TLS-ALL-PASS`, `V0495-SECRETS-ALL-PASS`,
`V0495-LANG-ALL-PASS`, self-host fixed point at generation 1.

## Next
0.0496: withdraw only when the missing atoms are no longer derivable from the remaining theory.
The two arms above then become a discriminating test — A keeps the rule, B withdraws — which is what
the current policy cannot do.
