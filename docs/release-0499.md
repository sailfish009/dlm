# Release 0.0499 — closure-difference queries replace hand-supplied counterexamples

## The problem 0.0498 left
`meta-compose` produced three candidates (j0, j1, j2); all three passed the six given counterexamples
and were admitted, giving 10 over-derived `grandparent` atoms. When a human pre-supplied those 10
atoms as prohibited, the kernel kept only j0. The question here is whether the system can obtain
those counterexamples itself, by choosing what to ask.

## Design
Corpus and the three candidates are unchanged from 0.0498. The initial prohibited list is **empty**.

- Query vocabulary is restricted to the target predicate (`grandparent`). An `ancestor` atom is
  entailed by every candidate, so one false answer on it would eliminate all three (D1).
- Oracle: true `grandparent` = the four 2-step pairs of the chain; everything else is false.
- `meta-diff` added to `meta.l` (`as \ bs`), used to compute each candidate's own atoms.
- Two update rules measured:
  - **both** — a true answer removes candidates that do **not** entail the atom; a false answer
    removes candidates that do.
  - **ceonly** — only false answers remove candidates (the original formulation).
- Query selection: `B` = first alive candidate's unique atom; `Bmax` = the candidate with the most
  unique atoms; `A` = random from the union of alive candidates' closures (10 fixed seeds).

## Measured
| queries to converge | both | counterexample-only |
|---|---|---|
| B (first candidate) | **1** | 6 |
| Bmax (largest unique set) | **2** | **2** |
| A random, 10-seed mean | 1.9 | 2.7 |
| pre-given counterexamples (0.0498 X) | — | 10 |

Every arm ends with one surviving rule — j0 — with 4 `grandparent` atoms and **0** over-derived atoms,
starting from **zero** counterexamples.

## What the numbers say
- The convergence claim holds: with no counterexamples given, all variants reach the exact closure
  (4 atoms, no overreach), using 1–2 queries.
- The "discriminating ≤ 2 < random" part holds only under the **counterexample-only** semantics
  (2 < 2.7). Under **both-answer** semantics random averages 1.9, because a single true answer
  already eliminates every candidate that fails to entail that atom — so the choice of query matters
  less.
- B's 6 under counterexample-only was my pick order: it started with j0's atoms and received four
  true answers before reaching j1. Preferring the candidate with the largest unique set fixes it
  (Bmax = 2). Recorded rather than hidden.
- Both are far below the 10 hand-supplied counterexamples of 0.0498's X arm.

## Purity
No probability, no score, no likelihood: the loop is `closure → set difference → query → register
prohibition → eliminate`. `meta-select-rat` is not called anywhere in the loop.

## Defects during the release
- D1: query vocabulary was not restricted to the target predicate; `pick-A` chose an `ancestor` atom,
  all three candidates entailed it, and a single false answer emptied the candidate set.
- D2: in the counterexample-only variant `pick-B` asked j0's atom, received `true`, eliminated
  nothing, and asked it again up to the 21-query cap. Fixed by tracking which atoms were asked.
- D3: `(define-function loop …)` with a self-recursive call crashed Maru at load. The name `loop`
  collides with something in the environment; renaming to `qloop` loads fine. Same class as the
  earlier `nil`/`cond` collisions — a reserved name, not a logic error.

## Gates
`G-QUERY` (53 gates) pins every number above, including the seeds' query lists and the final closure
size. `V0499-ALL-PASS`, `V0499-TLS-ALL-PASS`, `V0499-SECRETS-ALL-PASS`, `V0499-LANG-ALL-PASS`,
self-host fixed point at generation 1.

## Next
The loop now narrows candidates by asking about atoms only one candidate entails. What it cannot do
yet is decide what to ask when two candidates have identical closures on the current vocabulary —
i.e. when no distinguishing atom exists and the system must first extend the query vocabulary rather
than pick among them.
