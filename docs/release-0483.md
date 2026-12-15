# dlm 0.0483 — dual complexity, and why a fixed lambda does not work here

MPL's Eq. 12 scores a hypothesis by two terms: the cost of the metaprogram and the cost
of the program it produces. This release ports both terms to the DLM meta layer and
runs the ablation the paper reports (removing either term).

## Implementation (`src/dlm/meta.l`)
    meta-cost(th, prog)   = facts + rules + body literals + metaprogram length
    meta-coverage(th, gs) = number of goals derivable
    meta-score            = coverage - lambda * cost
    meta-select           = argmax over candidates

## Measured
    cost       memorize 3   generalize 7
    coverage   memorize 0   generalize 2   (carol and zzz)
    lambda=0   -> generalize (score 2)
    lambda=1   -> memorize   (score -3 vs -5)
    lambda=2   -> memorize   (score -6)

    carol  (ok (pr 0 (((var g1) carol)) ((given mt0))))
    zzz    (ok (pr 0 (((var g1) zzz)) ((given mt0))))

## The prediction that failed

P3 pre-registered: "dual complexity still prefers generalization, and zzz remains
covered" — i.e. the cost term is too weak to suppress over-generalization. The
measurement says the opposite: at λ=1 the cost term is strong enough to suppress
generalization **entirely**. The crossover is analytic:

    generalization wins  iff  λ < Δcoverage/Δcost

P3 is therefore REJECTED, and the reason matters: MPL's λ is not a free parameter — it
comes out of a likelihood that grows with the number of observations. The DLM's kernel
is discrete (derive / no-derive, certificate or not), so coverage jumps by whole goals
per example instead of accumulating smoothly. Without that likelihood layer, dual
complexity cannot express "generalize because the evidence supports it"; it can only
trade two integer counts.

## Corrections (re-checked after the first write-up)
Three statements in the first version of this note were wrong.

**1. "No intermediate λ is expressible."** False. Maru has no decimal literals
(`0.25` reads as two tokens, `1/2` is 0), but a ratio comparison is exact in integers:
`score = coverage*den - num*cost`. With that form, λ=1/4 selects generalization on the
two-goal set. `meta-select-rat` and `G-DUAL-RATIO` now assert this.

**2. "The crossover is 0.5."** Only for one goal set. Measured, with the same costs:

    goals {carol}       λ* = 0.250   (gen at 0, mem from 1/4)
    goals {carol, zzz}  λ* = 0.500   (gen at 0 and 1/4, mem from 1/2)

Including `zzz` — the over-generalized entity — in the coverage count doubles the
apparent value of generalizing. The goal set must exclude entities whose coverage *is*
the over-generalization being measured, otherwise the metric rewards the defect.

**3. The crossover also depends on the cost definition:**

    cost                     {carol}  {carol,zzz}
    facts+rules+literals+meta  0.250     0.500
    without metaprogram length 0.333     0.667
    facts only                 1.000     2.000

So "0.5" was a number produced by two choices (goal set, cost definition) that I made
without stating them. The defensible statement is the inequality, not the constant.

## A bug worth recording
`meta-select` first passed the candidate's *label* where the metaprogram was expected,
so `meta-len` returned 0 for a string and costs came out as 2/6 instead of 3/7. The verdicts were unchanged, which is exactly the sort of
error that survives without an explicit cost assertion — the gate now pins 3 and 7.

## Gates
`G-DUAL` asserts the cost/coverage counts, the three λ selections and the
over-generalization observation. Offline `V0483-ALL-PASS` (39 agent gates), TLS
`V0483-TLS-ALL-PASS`, self-host fixed point PASS.

## Boundaries
- Two candidate theories, two goals; the crossover 0.5 is specific to this example,
  not a general constant.
- Integers only: no fractional λ is expressible in the current Maru arithmetic.
- Coverage counts whole goals; there is no partial-match credit, which is the gap that
  makes the paper's likelihood layer non-transferable in its current form.
