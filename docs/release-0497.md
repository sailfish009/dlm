# Release 0.0497 — closed deductive learning loop, 3 arms, and the operator gap it measured

## The gap the experiment targets
0.0446–0.0496 built admission, certificates, stratified negation, warrant, and rederivation-safe
withdrawal (52 gates). `src/dlm/meta.l` was never called by `src/agent/agent.l` — the verification
kernel and the hypothesis-generation layer were disjoint. This release wires them into one loop and
asks whether the current meta-layer can actually close it.

## Design (preregistered in `00-prereg-0497.sh`)
Input is a fact stream and counterexamples only; no rule is given.
`parent(a,b) (b,c) (c,d) (d,e) (e,f)`; prohibited (must not be derived) `grandparent(a,d) (b,e)
(c,f) (a,e) (b,f) (a,f)`; held-out positives `grandparent(a,c) (b,d) (c,e) (d,f)`; held-out negatives
are the six prohibited atoms. Accuracy = (proved positives + unproved negatives) / 10.

| arm | proposal source |
|---|---|
| A memorize | none — facts only |
| B random | 10 uniform draws from a 10-rule grammar, each kernel-gated by `admit-rule` |
| C meta.l | `memorize` + `lg` over all 10 atom pairs, scored by `meta-select-rat` (num=1, den=1) |

## Result: the hypothesis fails, in the predicted direction
    A  acc 6   rules 2   violations 0     (memorize only: 4 held-out positives unprovable)
    B  acc 10  admitted 2/10  violations 0
    C  acc 6   admitted 0/10  violations 0

C equals A. All 10 `lg` proposals are produced and all 10 are refused:

    meta-lg(parent(a,b), parent(b,c))  ->  parent(g1,g2) <- mt-true()
    admit-rule(...)                    ->  (reject vacuous)

LGG over ground atoms of one predicate yields the maximally general head with a truth-marker body,
and a rule whose only body is derivable from everything adds no ground atom to the closure. The
operator set `{memorize, lg, delete}` contains no way to **compose a body condition**, so arms
C cannot produce `grandparent(X,Z) <- parent(X,Y), parent(Y,Z)` no matter how it is scored.

`meta-select-rat` did work: with training atoms as goals the score was `-1` for the memorize theory
and `1` for the LGG theory, and it selected the LGG theory — a correct decision for the criterion it
optimizes (coverage of training atoms) even though the chosen theory is vacuous at admission. That
is 0.0483's finding restated: the score measures coverage of the given goals and cannot see
admissibility.

## What did work
Arm B's admitted rules included `gg` and `grandparent`, giving acc 10. Withdrawal also transfers to
this path: retracting `"a" "b"` takes the score 10 → 9, drops `grandparent(a,c)`, and
`(dlm 'stale)` reports 2 entries. The 0493/0496 machinery works outside the dialogue path.

## Exploratory (post-hoc, disclosed): candidate-space size
Enlarging the grammar to 20 rules and drawing 10, across five seeds: acc 10 for 3 seeds, acc 6 for 2
— roughly the 40% predicted by `1-(19/20)^10`. Random's advantage is a property of the space size;
C's zero is a property of the operator set. So the gap is in **candidate generation**, not in
search or scoring.

## Gates
`G-LOOP` (52 gates): both accuracies, admission counts, zero violations, the P5 cascade, and C's 0/10.
`V0497-ALL-PASS`, `V0497-TLS-ALL-PASS`, `V0497-SECRETS-ALL-PASS`, `V0497-LANG-ALL-PASS`, self-host
fixed point at generation 1.

## Defect during the release
D1: my `modn` was subtraction-recursive, so the first call after `(set lcg-state 99991)` recursed
11,022 times and hit Maru's depth guard (`FATAL: infinite recursion guard`). I nearly read that as a
kernel defect; it was my helper. Reduced the seed before the first multiply.

## Next
0.0498: add a `compose` operator — build a rule whose body is two literals over the stream's
predicates with variables joined by a shared variable — then rerun the same three arms. The
falsifiable prediction flips: C must beat A, and match or beat B at equal candidate budget.
