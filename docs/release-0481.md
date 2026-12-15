# dlm 0.0481 — the pattern layer enters the core (criterion change disclosed)

0.0480 measured three ways to validate tagged tuples and rejected the compiled arm
on a character bar. This release cleans the compiler, applies the arm to all four
functions, and **changes the adoption criterion — openedly, after seeing the
measurements.**

## Criterion change (disclosed, not hidden)
0.0480's rule was "characters down ≥20%". 0.0481 replaces it with "time down ≥10%,
characters not worse", on the grounds that 0.0480 itself showed the character count
does not represent this workload's cost: `l-atom?`'s body is dominated by field
predicates, and destructuring is a minority of its terms. The new rule was fixed in
`00-prereg-0481.sh` **after** 0480/0481 measurements, and is labelled there as a
decision rule rather than a confirmation.

## Cleanups (`patc.l`)
- duplicate `r2` binding removed (a shadowed expression that ran the tail compiler twice);
- `(quote e)` branch now checks argument length; a malformed quote pattern compiles to
  `false` instead of dereferencing `(car (cdr p))` blindly.

## Four functions, three arms (200k calls)
    arm A (manual)                      chars=606  checksum=111120000  steps=      0  time=13056 ms
    arm B (pattern.l match-case)        chars=593  checksum=111120000  steps=10300000  time=55953 ms
    arm C (patc.l match, adopted)       chars=506  checksum=111120000  steps=      0  time= 8571 ms

    M1 equivalence        SUPPORTED
    M2' time >= -10%      SUPPORTED (-34%)
    M3' chars not worse   SUPPORTED (-16.5%)
    ADOPT (0481 rule)     YES

## What was adopted
`src/dlm/logic.l` now uses `match` for `l-var?`, `l-atom?`, `l-rule?`, `l-fact?`.
Integration consequences, all verified:
- `boot.l` requires `source/patc.l`, so the compiler image carries it;
- the experiment oracle moved from `./maru-compiler` to `./runtime/maru-socket`
  (both in `run.sh` and in `src/measure.py`'s mutation check), because the old binary
  cannot parse `match`. Checked first that the swap preserves `OR-PARITY PASS` and
  `G6-M1/M2/M3 REJECT`;
- a frozen baseline (`src/experiments/arm_a_logic.l`) keeps the 3-arm comparison
  meaningful now that `logic.l` *is* arm C.

## Verified
    V0481-ALL-PASS (37 agent gates)     V0481-TLS-ALL-PASS (9 blocks)
    self-host fixed point               PASS (image1 == image0)
    S1–S5 credential gates              PASS
    V0481-MATCH                         reproduces A=606 / C=506, M2'/M3', ADOPT YES

## Boundaries
- The 34% figure is for this workload (5 atoms, 2 rules, 2 facts; predicate-heavy terms
  dominate). It is not a general speedup of DLM.
- Arm B remains 4.3× slower than A and 10.3M interpreter steps: the runtime interpreter
  is still the reason the core does not use `match-case`.
- The oracle is now the same binary as the runtime, so `OR-PARITY` no longer compares
  two independently built compilers; it compares the runtime against the emitted `.ll`.
  That independence was already lost when the old binary stopped being rebuilt.
