# Release 0.0509 — raw integer features + learned 6×5 linear weights (kernel verdicts only)

## Motivation (0508 boundary)
The 0508 feature-conditional rule used hand thresholds (`has-2hop`, `max-out-deg ≥ 3`,
`max-in-deg ≥ 3`), so a 3-node star (deg 2) fell into "other" → static order, and a star with one
2-hop edge was bucketed as "chain". This release replaces the buckets with a learned linear scorer.

## Model
- Features (raw integers from `pv-pairs`, no family label):
  `f = (1, n-2hop, max-out-deg, max-in-deg, n-edges)`
- Weights: `spatial.l` matrix `mx-new 6 5 0` (6 candidate cells × 5 features).
- Score: `dot(row, f)`; order = score descending, tie by cell index.
- Learning signal: **only** the kernel verdict. For each training task, each cell:
  accept → row += f, reject → row −= f. (`row-add!` uses `mx-set`; `set` on a function call is not a place.)

## Learned rows (after 12 training tasks: 4 chain, 4 star, 4 revstar)
    L-W ((-12 -8 -20 -20 -36) ... cell 3: (-4 -8 4 -12 -12)  cell 4: (-4 -8 -12 4 -12)
         cell 5: (-4 8 -12 -12 -12))

## 4-arm comparison (attempts to first acceptance)
| task set | static | pooled | 0508 bucket | **0509 linear** |
|---|---|---|---|---|
| ID (4-node, 3 families, 6 tasks) | 30 | 12 | 6 | **6** |
| size OOD (3-node star/revstar, 5-node chain/star) | 19 | 7 | 11 | **4** |
| noise OOD (star + one 2-hop edge) | 8 | 2 | 10 | **2** |

- The linear arm matches the manual bucket on ID (6) and beats it on OOD (4 vs 11 size; 2 vs 10 noise — the
  bucket mis-classifies the noisy star as "chain").
- Pooled global is competitive on noise (2) because its top-tie list happens to start with cell 3, but it
  is worse on size OOD (7 vs 4).
- Features are scale-free: `L-SIZE-FEATS` shows raw degrees 1/2/4, and the same rows rank the correct cell
  first in every OOD case.

## Gates
Agent 62 → 63 (`G-LINEAR`). `V0509-ALL-PASS`, `V0509-TLS-ALL-PASS`, `V0509-LANG-ALL-PASS`,
`V0509-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
