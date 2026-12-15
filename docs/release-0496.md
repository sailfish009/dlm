# Release 0.0496 — over-withdrawal fixed: withdraw on lost evidence, not on changed evidence form

## What 0.0495 fixed in place
`G-REDERIVE` asserted the defect: after `retract "x" "y"` a rule was withdrawn even when its premise
was rederived by `R0`, and in both arms (rederivable / not) the withdrawal decision was identical.

## The three boundaries, fixed before the change
Recorded in `00-prereg-0496.sh`:

**B1 — block self-support.** The closure used for the verdict is computed over the theory **minus the
rule being judged** (`drop-rule-by-val (all-rules) r`). Over the full rule set a rule would rederive
its own warrant atoms and survive forever.

**B2 — judge by leftover closure, not by re-certification.** The verdict asks whether the warrant
atoms survive in the leftover theory. Re-certifying the whole rule does **not** discriminate here:
the corpus still has `parent(y,z)`, so `GP` still derives `grandparent(y,w)` and both arms return
`certified` (gate `P4-A-CERT`, `P4-B-CERT`). Choosing re-certification would have produced a gate
with no discriminating power. That is why the criterion is fixed explicitly.

**B3 — tier/dependency stay a snapshot.** `warrant tier` and `ds` remain what they were at admission;
only the withdrawal decision became dynamic. So in arm A the surviving `GP` still reads `tier base,
ds ()` even though its survival now depends on `R0`. This mismatch is named, not hidden (`RA-TIER
base` is a gate expectation).

## Verdict vocabulary
`warrant-stale-why` now returns four values:

| verdict | meaning | mode 1 action |
|---|---|---|
| `()` | every warrant atom is a present fact | keep |
| `supported` | missing from facts, still derived by the leftover theory | keep, report |
| `fact` | missing from the leftover closure too | withdraw |
| `rule` | a dependency rule is gone | withdraw |

`warrant-cascade` acts only on `rule`/`fact`; `supported` is reported but does not drive the loop
(otherwise the fixed point would never be reached).

## Measured
| arm | after | withdrawn | `grandparent(x,z)` | stale reason |
|---|---|---|---|---|
| A (rederivable) | `retract "x" "y"` | **0** | **present** | `supported` |
| A-2 | then `retract "y" "x"` | **1** | gone | — |
| B (not rederivable) | `retract "x" "y"` | **1** | gone | — |

The over-withdrawal is gone and the two arms now differ, which they could not before.

## One consequence worth stating plainly
`(dlm 'stale)` now also reports `supported` rules — rules that lost nothing in practice, only their
fact form. The list is therefore not "what was lost" but "what no longer follows from facts alone".
A consumer must read the reason tag rather than the list length.

## Gates
`G-REDERIVE` expectations deliberately reversed (0.0495 asserted the defect; 0.0496 asserts the
fix), including `P4-A-CERT`/`P4-B-CERT` so the choice of criterion stays visible. Agent suite 51.
`V0496-ALL-PASS`, `V0496-TLS-ALL-PASS`, `V0496-SECRETS-ALL-PASS`, `V0496-LANG-ALL-PASS`, self-host
fixed point at generation 1.

## Defect during the release
D1: the `G-REDERIVE` block replacement failed because that gate is the file's last block, so the
`\n# G-` delimiter I used to find its end does not exist after it. Replaced by line range. My splicing
tool error again — the same editing hazard as 0.0489/0.0491/0.0492, now caught by `G-UNIQUE`
(duplicates) and by the gate expectations themselves.
