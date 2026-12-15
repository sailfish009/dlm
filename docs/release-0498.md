# Release 0.0498 — `compose`: the missing operator, and what the accuracy metric did not see

## Trigger
0.0497 measured that `meta.l`'s `{memorize, lg, delete}` cannot propose an admissible rule (10
proposals, 0 admitted), that arm C therefore ties the memorize baseline at accuracy 6, and that the
bottleneck is **candidate generation**.

## Change
`src/dlm/meta.l` gains `meta-preds` (distinct predicates of an atom list) and `meta-compose`:
given a head predicate and a list of body predicates it emits rules whose body is two literals over
those predicates in three join patterns,

    j0  p1(x,y), p2(y,z)
    j1  p1(x,y), p2(x,z)
    j2  p1(x,y), p2(z,y)

with fresh variables per candidate (0.0491 D1) and all identifiers derived from the input — the head
predicate comes from the prohibited atoms, the body predicates from the fact stream.

## Measured, same 3 arms
| arm | proposals | admitted | accuracy | `grandparent` atoms in closure |
|---|---|---|---|---|
| A memorize | — | — | 6 | 0 |
| B random ×10 | 10 | 2 | 10 | 4 |
| C meta.l + compose | 3 | **3** | **10** | **14** |

P1 (C > A) **SUPPORTED**; P2 (C ≥ B) **SUPPORTED**; P3 (compose admitted ≥ 1) **SUPPORTED** with 3
proposals versus B's 10 draws; violations 0 in every arm.

The other 0.0497 operators are unchanged and still contribute nothing: `lg` is 10 proposals / 0
admitted.

## What the pre-registered metric missed (disclosed)
C admits **all three** join patterns, so its closure holds 14 `grandparent` atoms — the 4 correct ones
plus `(a,b)…(e,f)` from j1 and `(a,a)…(e,e)` from j2. Arm B's closure has only the 4 correct atoms.
The accuracy metric reaches 10 for C because it only tests the 6 prohibited atoms and the 4
positives; the other 10 over-derived atoms were never named as prohibited.

That is a property of the **counterexample set**, not a bug: with 6 named counterexamples the kernel
has no ground to refuse j1/j2. So the preregistered number is not a precision measure.

## Exploratory (post-hoc, disclosed)
Re-running with the 10 over-derived atoms added to the prohibited list makes the inputs a complete
counterexample set for this predicate:

    X-TRY 3   X-ADM 1   X-RULES 3   X-ACC 10   X-GP-COUNT 4

`compose` still proposes 3, and the kernel now rejects the two wrong patterns, leaving exactly the
correct rule and 4 atoms in the closure. Candidate generation and selection authority are separate,
and precision is decided by how complete the negative evidence is.

## Still missing
When counterexamples are incomplete, nothing ranks the surviving candidates. `meta-select-rat`
selected the vacuous LGG theory again (`C-SELECT`), because its score measures coverage of the given
training atoms. 0.0483's gap is intact.

## Gates
`G-LOOP` updated to the 0.0498 expectations, including the over-derivation count (14) and the
exploratory arm X (1 admitted, closure 4) so both readings stay visible. Agent suite 52.
`V0498-ALL-PASS`, `V0498-TLS-ALL-PASS`, `V0498-SECRETS-ALL-PASS`, `V0498-LANG-ALL-PASS`, self-host
fixed point at generation 1.

## Next
The remaining question is ranking under incomplete negative evidence. With `compose` + kernel as the
admissibility filter, the scoring layer is now the only thing standing between 3 candidates and 1:
a complexity or minimality term over the derived closure (e.g. prefer the rule whose closure is the
smallest superset of the observed positives) is testable on this exact corpus.
