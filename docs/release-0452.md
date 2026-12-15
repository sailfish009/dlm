# dlm 0.0452 — training levers on the residual, and a metric that lied

C1 left a residual attributed to the network (`fd_net` bp mean 78.8) and a bimodal
extraction gain. This release tests whether a training lever reduces that residual
and whether the extraction gain follows, on seeds 240-279 — unused by 0443, 0450
and 0451. Arms were fixed before measurement: `L0` (none), `L1` weight decay 0.01,
`L2` weight decay 0.05, `L3` momentum 0.9. `WD=0,MOM=0` reproduces the 0451 binary
output byte for byte, and gradcheck still passes.

## Results (40 seeds, fd(basis,CLEAN) on 1024 inputs)

    arm    wd  mom   fdnet     E0     E3     E5   E5-E3  fd0_E3
    L0   0.00  0.0   137.6  252.8  162.2  257.5   +95.3    0.35
    L1   0.01  0.0   362.2  301.4  196.5  257.5   +61.0    0.20
    L2   0.05  0.0   491.2  454.4  236.3  257.5   +21.2    0.17
    L3   0.00  0.9   367.7  428.6  226.0  257.5   +31.5    0.17

    C2-H1  fdnet reduction           REJECTED  (best arm +163% instead of -15%)
    C2-H2  E3 not degraded           REJECTED  (196.5 / 236.3 / 226.0 vs 162.2)
    C2-H3  tie regime is training    REJECTED  (16/16 seeds "improve")
    C2-H4  regime-split gap          reported  (fdnet<120 gap +119.5, >=120 +65.8)

Both levers move the network away from CLEAN. L2 decay shrinks the trained
weights, which flattens the logits, and momentum destabilises the fixed 64-epoch
schedule. Neither is a fix for the residual.

## The metric trap in C2-H3
`C2-H3` was pre-registered as a relative test: on the 16 seeds where L0's E3 ties
E0, does any lever make E3 < E0? All 16 flip to "improved", which would read as
*the tie was a training deficiency*. Absolute values say the opposite:

    |T| = 16          mean E0   mean E3   E3-E0
    L0                  147.5     147.5     0.0
    L1                  280.0     204.0   -76.0
    L2                  432.5     192.0  -240.5
    L3                  429.0     205.0  -224.0

Every lever makes E3 worse than L0's 147.5 while degrading E0 much more, so the
difference turns negative. The win is manufactured by the comparator.

Across all 40 seeds the absolute picture is uniform: mean E3 rises by +34.3 (L1),
+74.1 (L2), +63.8 (L3), and no lever beats L0 on more than 12 of 40 seeds.

The pre-registered verdict stands as REJECTED, and the lesson is recorded in the
gate rather than corrected after the fact: a wins-versus-baseline count is only
meaningful next to the absolute values of both arms on the same seeds.

## Gates
`verify.sh` asserts the parity line and all three verdict lines, so flipping any
of them breaks the build. Full suite: `V0452-ALL-PASS`.

## Next
The residual is not shrinkage. A lever worth testing is one that changes *which*
function the network converges to rather than the scale of its weights, and the
tie regime needs an absolute-error selector, not a relative one.
