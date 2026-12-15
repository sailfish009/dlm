# Release 0.0501 — searching for superadditivity: two traps, one structural answer

## What 0500 left
Workload A gave exactly additive token savings (gap 0 in ALL/AP/AC). This release tries to **falsify**
additivity with a workload designed for surface overlap, and fills in the runtime metric.

## Workload B (overlap-prone), 3 functions
| function | shape |
|---|---|
| `b1` | a filter lambda whose body is a pattern match (pattern inside lambda) |
| `b2` | a map lambda whose body is a `clause` (clause inside lambda) |
| `b3` | a pattern binding consumed by an Arc lambda (lambda inside pattern) |

## Result: additive again — after removing one measurement trap
First pass gave gap **+2** (ALL 87 vs 18+67+2=87? no: 18+67+2=87... reported +2 because A was 16).
The cause was my own variant: I wrote `[(and ...)]` (a single form inside brackets), which keeps the
parentheses and costs 2 tokens more than the minimal `[and ...]` form. With the minimal form:

    arm     tokens   d
    base       168  +0
    A          150  -18
    P          101  -67
    C          166  -2
    AP          83  -85
    AC         148  -20
    ALL         81  -87

    savings A=18 P=67 C=2 → AP=85, AC=20, ALL=87 → gap ALL/AP/AC = 0

So the apparent synergy was a spelling artifact. Recorded as P4 in the prereg; the gate pins the
minimal-form counts so the trap cannot silently return.

## Runtime (P3)
Workload A functions called 20000 times per arm: 853–939 ms across all 7 arms, identical bench
checksum `100000`. Surface choice does not change runtime cost.

## Structural conclusion
The token savings are additive because each surface rewrites a different node, and **no surface
produces a template that another surface rewrites**:
- Arc `[...]` expands in the **reader**, before anything else.
- `match` (patc) and `clause` (deduce) expand at **load** time via `define-form`.
- The one place Arc's output reaches another surface is the pattern position — and that is the
  interference 0500 documented, not an enabling.

Superadditivity would require an enabling relation; the tree has none. The measured gap is 0 on both
workloads (7 arms each, same outputs).

## Gates
`G-SYNERGY-B` (55 gates) pins workload B's token counts, the three gap lines, semantic equality and
the runtime bench (all 7 arms reach `bench_acc=100000`). `V0501-ALL-PASS`, `V0501-TLS-ALL-PASS`,
`V0501-SECRETS-ALL-PASS`, `V0501-LANG-ALL-PASS`, self-host fixed point at generation 1.

## Verdict on the task's S2
No synergy point found; the absence is now a gate on two independently constructed workloads, with
the mechanism stated. Adopting a surface therefore needs no synergy argument — each is justified by
its own single-axis measurement (0472–0481, 0475).
