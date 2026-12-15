# dlm 0.0450 — 0449 fixes, and the [C] axis restarted on unused seeds

## A0 — 0449 review defects
Three fixes, each with a regression gate that fails on 0.0449.

`pv-sguards` was never cleared by `retract-turn` or `k-load`, so a withdrawn guard
stayed in force and a second `load` in the same process accumulated duplicates.

    GT-BEFORE (1 ())    GT-RET (retracted t2 ...)
    GT-AFTER-GUARDS 0   GT-AFTER-BUDGET true
    GL-L1G 1            GL-L2G 1

`ingest-checked` tested stratification against the guards already stored, so a
guard arriving after the rules it constrains was admitted and then collapsed the
closure.

    GA-PRE true   GA-GUARD (reject unstratified)   GA-GUARDS 0   GA-POST true

Two documentation claims were wrong and are corrected in `release-0449.md`:
`ds-guard-of` matches on `l-atom-key` (predicate plus arguments) and returns only
the first guard, and `n-stratified?` is an EDB condition on negated predicates,
not a general cycle check.

Agent gates: 19 → 22.

## C1 — extraction operators on seeds 160-199
Pre-registered in `00-prereg-0450.sh` before measurement. 40 seeds never used in
0443 (120-139 exploratory, 140-159 confirmation). Coordinates unchanged:
NTRAIN=80, EPOCHS=64, contamination p=0.3.

    net   arm   mean  median  fd=0  fd>=200
    bp    E0   220.3     248  0.20     0.68
    bp    E3   121.8     104  0.40     0.40
    bp    E5   202.6     236  0.25     0.68
    local E3   199.2     236  0.25     0.70

    FD-NET(CLEAN): bp mean 78.8 median 52 ; local mean 485.9
    INDEP-PY: 40/40 seeds, all six arms recomputed from the emitter

### Verdicts (as pre-registered)
- **C1-H1 SUPPORTED** — `mean(fd_E5) - mean(fd_E3) = +80.8`. The network's
  information contributes; 0443's +98.8 reproduces in sign and rough size.
- **C1-H2 REJECTED** — E3 beats E0 on 17/40, below the 28/40 bar.
- **C1-H3 REJECTED** — fd==0 rate 0.40 clears 0.25, median 104 misses the 60 bar.

### Post-hoc observation (not part of the pre-registered verdict)
E3 is never worse than E0 on these 40 seeds: 17 better, 23 equal, 0 worse. Of
those 23 ties only 8 are saturated (E0 fd==0); the other 15 are genuine
no-improvement cases where both arms land on the same non-zero error (e.g. seed
162: E0 224, E3 224, E5 344). E3 reaches fd==0 on 16 seeds against E0's 8.

So the aggregate "E3 wins" statement is bimodal in a way the win-count threshold
cannot see: extraction either reaches the exact basis or leaves the contaminated
one untouched.

## C2 — deliberately not measured here
The residual error attributed to the network (`fd_net` bp mean 78.8) needs a
training-lever experiment (weight decay, momentum, residual gate). Adding arms
after seeing C1 would be post-hoc arm selection, so C2 requires its own
pre-registration.

## Gates
Full suite: `V0450-ALL-PASS`, including `V0450-C1-EXT` (40/40 independent
recompute) and the three C1 verdict lines echoed unmodified.
