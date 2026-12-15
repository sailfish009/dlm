# dlm 0.0469 — is there any headroom for a learned ranker in proof search?

0.0468 showed that surface features cannot predict acceptance. This release asks the
prerequisite question for the [C] axis proper: **does rule order change the cost of
proof search?** If not, a ranker has nothing to improve and the experiment should stop.

## Setup
- Facts: a `parent` chain `0→1→…→8`.
- Rules: 6 — the two correct `ancestor` clauses plus four decoy clauses that unify on
  the head but never apply (their body predicates have no facts).
- Orderings: O0 (correct rules first), O1 (decoy first), O2 and O3 (fixed shuffles).
- Goals: `ancestor(0, d)` for d = 2…7. Metric: `*p-prove-probes*` after `p-prove`.

## Result
    depth     O0     O1     O2     O3   max/min   save
        2      4    406     31    343    101.5   0.99
        3      8    399     53    300     49.9   0.98
        4     13    393     76    258     30.2   0.97
        5     19    388    100    217     20.4   0.95
        6     26    384    125    177     14.8   0.93
        7     34    381    151    138     11.2   0.91

    P1 order sensitivity (max/min >= 1.5)   6/6   SUPPORTED
    P2 saving headroom (>= 25%)             6/6   SUPPORTED
    P3 depth correlation (pooled > 0.5)           REJECTED (pooled +0.08)

The same goal costs between 4 and 406 probes depending only on clause order — a 101×
spread at depth 2. This is a large, measurable quantity, and it is not a property of
the goal's depth.

## P3: a defect in my own pre-registration
I specified P3 as a pooled Spearman correlation over all orderings. Per ordering the
correlation is exact but opposite in sign:

    O0 +1.00   O1 -1.00   O2 +1.00   O3 -1.00   pooled +0.08

With the useful clauses first, deeper goals cost more (as expected). With decoys first,
deeper goals cost *less*, because the search fails fast on a long chain while shallow
goals explore more alternatives. The pooled test therefore rejects a hypothesis that is
true within each ordering — the measurement is fine, the pre-registered statistic was
wrong. Recorded as D1 in `00-prereg-0469.sh`.

## What this establishes
There is real headroom: up to 99% of probes are wasted on clause order. A ranker that
places the applicable clause first would capture most of it. The next [C] step is
therefore justified — and it has a cost metric to beat that is kernel-native, not a
proxy.

## Gates
`V0469-HEADROOM` regenerates the grid, runs the kernel, and asserts both supported
verdicts and the rejected P3 (so the record of that rejection cannot silently flip).
Offline: `V0469-ALL-PASS`.

## Boundaries
- One rule family (`ancestor`), one fact shape, six goals; the 101× figure depends on
  the decoys being pure failures.
- `*p-prove-probes*` counts SLD resolution steps, not wall-clock or memory.
- The orderings are four fixed permutations chosen by hand; no learning is involved
  yet.
