# dlm 0.0451 — why E3 sometimes gains nothing: a threshold rule that did not generalise

0.0450 left a bimodal result: on seeds 160-199 the train-error greedy flip (E3) was
17 wins, 23 ties, 0 losses against the dead-zone baseline (E0). This release asks
whether the tie/win split is predictable, fits a rule on that sample, freezes it,
and tests it on seeds never used anywhere in the line.

## Exploration (seeds 160-199, labelled post-hoc)
Features available per seed: `nflip`, `err0` (contaminated train error),
`fdnet_bp` (functional distance between the trained network and CLEAN),
`fdnet_loc`, `fd_contam`.

    fdnet_bp  improved mean 137.94   no-improve mean 35.09
    err0      improved mean  40.24   no-improve mean 35.17
    nflip     improved mean   4.29   no-improve mean  3.78

Only `fdnet_bp` separates. A threshold at 120 scores 0.800 on this sample; the best
non-oracle thresholds reach 0.650 (`err0`) and 0.600 (`nflip`) against a 0.575
majority baseline.

## Confirmation (seeds 200-239, pre-registered `00-prereg-0451.sh`)
Threshold frozen at 120. No re-fitting.

    P-C1  fdnet_bp >= 120 -> acc 0.675  TP 14 FP 4 FN 9 TN 13   REJECTED  (bar 0.70)
    P-C2  err0 best 0.575, nflip best 0.650                      SUPPORTED (insufficient)
    P-C3  improved mean 159.26 vs no-improve 63.94               SUPPORTED (direction)

`P-C1` fails: 0.675 against a 0.70 bar benchmarked to a 0.575 majority baseline.
The exploratory 0.800 shrank on contact with fresh seeds, which is the expected
behaviour of a threshold fitted to 40 points.

`P-C3` holds on the direction: when extraction gains anything, the network sits
much further from CLEAN. `P-C2` holds on the negative: the two training-time
features available without an oracle do not separate the regimes.

## What this establishes
The win/tie split tracks network-vs-CLEAN distance, and that distance is an
oracle quantity. A selector built on it explains the bimodality but cannot be
deployed, because a system that knew the distance would already know the answer.
No training-time feature tested here substitutes for it.

Said precisely: the correlation is real in direction (P-C3, both samples) and the
binary threshold is not (P-C1, fresh sample). Reporting the sign without the
failed threshold would overstate the result.

## Gates
`verify.sh` echoes the three verdicts verbatim and asserts the reproduced numbers
(`V0451-REGIME`), so a future change that silently flips P-C1 to SUPPORTED breaks
the build. Full suite: `V0451-ALL-PASS`.

## Next
`C2` (treating the residual `fd_net` bp mean 78.8 with a training lever) remains
unmeasured and requires its own pre-registration. The negative result here also
narrows it: a lever that only helps seeds whose network is already close to CLEAN
would raise `fd_net` without moving the extraction gain, so C2 should report the
gain split by regime rather than a single mean.
