# Arc × Shen × Maru — synergy verdict

## Question
Do Arc surface, Shen pattern/clause surfaces, and Maru's `define-form` mechanism compound — i.e. does
combining them save more than the sum of their individual effects?

## Answer: no superadditivity — the effects are exactly additive, and structurally so.

### Measurements (two independently constructed workloads, 7 arms each)

Workload A (`tools/gen_synergy_corpus.py`): 4 functions, each axis applies to some of them.
| arm | tokens | Δ |
|---|---|---|
| base | 200 | 0 |
| A (Arc) | 190 | −10 |
| P (patc `match`) | 119 | −81 |
| C (`clause`) | 198 | −2 |
| AP | 109 | −91 |
| AC | 188 | −12 |
| ALL | 107 | −93 |

savings A=10 P=81 C=2 → AP=91 AC=12 ALL=93 → **gap 0** in all three combinations.

Workload B (`tools/gen_synergy2.py`, overlap-prone: lambda-in-pattern, pattern-in-lambda, clause in
lambda): base 168 → A 150 P 101 C 166 AP 83 AC 148 ALL 81; savings A=18 P=67 C=2 → AP=85 AC=20
ALL=87 → **gap 0** again.

Runtime (workload A × 20000): 7 arms 853–939 ms, identical checksum `100000`. Load time 125–128 ms.
All 7 arms of both workloads return the same results.

### Why additive (structural)
Each surface rewrites a different syntactic node, and no surface produces a template that another
surface rewrites:
- Arc `[...]` expands in the **reader** (before macro expansion).
- `match` (patc.l) and `clause` (deduce.l) expand at **load** time via `define-form`.
- The only place Arc's output reaches another surface is the pattern position — and there it is an
  *interference*, not an enabler: `(match [a b] x true false)` reads `[a b]` as `(lambda () (a b))`
  and silently matches nothing.

Superadditivity would need one surface to enable another; the tree has none. (Subadditivity is
possible — a non-minimal Arc spelling costs extra tokens — and was measured: `[(and ...)]` is 2
tokens longer than `[and ...]`.)

### What this means for adoption
Each surface is justified by its own single-axis measurement (Arc generated-code −35.1% tokens
0.0475; patc `match` −34% time and 9→0 interpreter steps 0472/0481; `clause` −4% 0475). Combining
them is safe (composes without interference except the documented pattern-position hazard) and saves
46.5% of tokens on workload A. No synergy claim is needed or supported.

## Reproduce
    cd /research/dlm_v0.0502 && bash verify_all.sh        # 6 min, exit 0, prints SYNERGY-ALL-PASS
    python3 /research/dlm_v0.0502/tools/measure_synergy.py
    python3 /research/dlm_v0.0502/tools/measure_synergy2.py
    python3 /research/dlm_v0.0502/tools/bench_synergy.py
