# Release 0.0510 — class imbalance, 3-family noise OOD, and integer perceptron vs 1-pass sum

## Question (0509 falsification)
0509's update rule added `+f` for accepted cells and `−f` for rejected ones on every training task
(1-pass sum). Two falsifiers:
- **imbalance**: with an 8:2:2 training mix, minority-family cells might be drowned by chain rejects;
- **noise OOD**: 0509's noise set only had `noise-star` tasks (good cell 3), where the pooled tie order
  happened to start with cell 3.

## Setup
- Allowed atom set is now **defined by the good rule's own closure** on the task graph
  (`allowed-of`), so noise graphs with extra edges stay well-defined.
- Noise OOD covers all three families: `noise-star` (good 3), `noise-rev` (good 4), `noise-chain`
  (good 5) — 2 tasks each = 6 tasks.
- Training mixes: BAL = 4:4:4 (12 tasks), IMB = 8:2:2 (12 tasks).
- Two update rules: 1-pass sum (accept +f, reject −f every task) vs integer **perceptron**
  (predict top cell by dot; if wrong → w[accept] += f, w[pred] −= f), 3 epochs.

## Results (attempts to first acceptance)
| arm | ID (6) | SIZE (4) | NOISE (6) |
|---|---|---|---|
| static | 30 | 19 | 30 |
| pooled (0508) | 12 | 7 | 12 |
| manual bucket (0508) | 6 | 11 | 24 |
| sum, balanced | **6** | **4** | **8** |
| sum, imbalanced 8:2:2 | 10 | 7 | 10 |
| perceptron 3ep, balanced | 6 | 4 | 14 |
| perceptron 3ep, imbalanced | **6** | **4** | 14 |

Findings:
1. **Imbalance hurts the sum rule** (ID 6→10, SIZE 4→7, NOISE 8→10) — the 0509 hypothesis is
   confirmed. The perceptron is **imbalance-robust** (6/4 both mixes).
2. **Perceptron is worse on noise OOD** (14 vs 8): its cell-5 weight keeps a large `n-2hop` term
   (`(1 6 -3 1 3)`), and `noise-star`/`noise-rev` have `n-2hop = 1`/`4` → cell 5 outranks the true
   cell. The raw `n-2hop` feature is confounded by a single added edge.
3. Bucket regressed on SIZE (11) and NOISE (24) — 0509 already showed this; noise with three
   families is worse for the thresholds (noise-rev has 2-hop → "chain").
4. Perceptron rows are sparse: cell 0/1/2 never accepted and barely updated:
   `((-1 -2 -1 -1 -3) (0 0 0 0 0) (0 0 0 0 0) (0 0 4 -4 0) (0 -4 0 4 0) (1 6 -3 1 3))`.

## Open boundary (measured, not fixed)
The linear model has no feature that separates "a 2-hop chain" from "an extra edge on a star".
Candidate next features: fraction of nodes with out-degree 1 (chain), or a normalized 2-hop count
(n-2hop / n-edges).

## Gates
Agent 63 → 64 (`G-LINEAR2`). `V0510-ALL-PASS`, `V0510-TLS-ALL-PASS`, `V0510-LANG-ALL-PASS`,
`V0510-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
