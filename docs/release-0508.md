# Release 0.0508 — observed-feature-conditional weights, 3-family 4-arm comparison

## From the 0507 review
1. **pooled-global baseline added**: weights trained on the *same mixed data* (all families pooled),
   instead of chain-only weights reused as the mixed baseline.
2. **oracle vs feature-conditional separated**: the oracle arm uses the hidden family label; the
   conditional arm derives the feature from `pv-pairs` only.
3. **3 families** (chain → cell 5, star → cell 3, revstar → cell 4), 4 arms.

## Features observed from the task facts (`pv-pairs` only, no label)
- `has-2hop`: exists `parent(x,y)` and `parent(y,z)` → `"chain"`
- else max out-degree ≥ 3 → `"starout"`
- else max in-degree ≥ 3 → `"starin"`
- else `"other"`

`W-FEATS (chain starout starin)` — the features separate the three families without labels.

## Weight contract (kernel facts)
- 72 verdicts → kernel facts `verdict(cell, task, verdict, feat)` (`W-KCLOS 72`)
- `pref(feat|pooled, cell, score)` atoms computed from the closure (`W-PREF-N 24`) and loaded as facts
- ordering reads `pref` from `(pv-closed)`: `W-PREF-IN-CLOSURE (4 -4)`
- orders: chain `(5 0 1 2 3 4)`, starout `(3 0 1 2 4 5)`, starin `(4 0 1 2 3 5)`,
  pooled `(3 4 5 0 1 2)`

## 4-arm held-out (mixed 3 families × 2 tasks each)
| arm | attempts | note |
|---|---|---|
| static row-major | **30** | |
| pooled global | **12** | top-3 tie (cells 3,4,5 all score −4) → tie-break by index |
| feature-conditional | **6** | feature from facts only, order looked up from pref facts |
| oracle (hidden label) | **6** | same number — the observable feature recovers the family |

So the pooled global baseline already halves static (30 → 12) because the learned slots are
top-tied, but it cannot break the tie by task; the observed feature splits it (12 → 6 = oracle).

## Two defects found while measuring (recorded)
- `all-pairs` produced only the upper triangle (mapped over the remaining list), so lower-triangle
  atoms were missing from the prohibited set and cells 4/0/1 were wrongly admitted on some families.
  Fixed to a full cross product (`all-pairs*`).
- `total-att-cond` called `ktask` (which resets `pv-sfacts`) before sorting with `pv-closed`, so the
  pref facts were gone and the conditional arm fell back to index order (30). Fixed by precomputing
  `FEAT_ORDERS` from the pref closure.

## Verification
62 agent gates (`G-WEIGHT` updated), `V0508-ALL-PASS`, `V0508-TLS-ALL-PASS`, `V0508-LANG-ALL-PASS`,
`V0508-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
