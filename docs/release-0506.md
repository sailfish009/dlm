# Release 0.0506 — 2D/3D space library family, and nondeterministic choice as accumulated weight

## Goal
Provide a family of spatial libraries (not one grid), and make nondeterministic choice accumulate
"model weight" as deductive facts: each choice's outcome is recorded only by the kernel verdict, and
the accumulated record orders the next choice enumeration. Measure whether that reduces wasted
expansions on held-out tasks against static and random controls.

## Spatial libraries (`src/dlm/spatial.l`)
| library | invariant checked |
|---|---|
| `grid2` W×H | `(g2-at g i j) == (array-at a (+ (* i W) j))`, fold counts W·H |
| `grid3` W×H×D | `(g3-at g i j k) == (array-at a (+ (* (+ (* i H) j) D) k))` |
| `torus2` wrap | `(t2-at t i j) == (g2-at (mod i W) (mod j H))` |
| `sparse` (i,j)→v | assoc lookup with default |
| `nbhd` | `nb4` = 4 coordinates, `nb8` = 8 |
| `layer3` | z-plane slice of grid3 |
| `matrix` | row-major `mx-at`, column `mx-col` |
| `choose-all` (define-form) | `(choose-all v xs body)` ≡ `l-map` |
| `ag-run` | explicit agenda loop (returns expansion count) |

Defect found while measuring: `sp-mod` written as subtractive recursion hits Maru's depth guard
(10001) when the divisor is 1; rewrote it with integer division (`/` truncates).

## Weight loop (`src/agent/test_weights.l`)
- 6 candidate rules placed on a 2×3 `grid2` (row-major index 0..5). Only cell 5
  (`grandparent(X,Z) <- parent(X,Y), parent(Y,Z)`) is admissible on chain tasks; the others are
  counterexamples or vacuous.
- Training: 4 chain tasks × 6 cells → 24 kernel verdicts via `admit-rule`:
  - accepts = 4, all at cell 5 (`W-VD-GOODCELL (5 5 5 5)`)
  - scores (`accept − reject`): cell 5 = **4**, all others **−4**
  - `pref` atoms written as deductive facts (6)
  - order by score → `(5 0 1 2 3 4)`
- Held-out (4 new chains), attempts until first acceptance:
  | ordering | total attempts |
  |---|---|
  | weight order | **4** (1 per task) |
  | static row-major | **24** (6 per task) |
  | random (5 seeds) | 24, 4, 20, 20, 8 (mean 15.2) |

Wasted expansions: weight 0, static 20, random mean 11.2.

## Gates
Agent suite 60 → 62 (`G-SPATIAL`, `G-WEIGHT`). `V0506-ALL-PASS`, `V0506-TLS-ALL-PASS`,
`V0506-LANG-ALL-PASS`, `V0506-SECRETS-ALL-PASS`, self-host fixed point at generation 1.

## Final verification
    cd /research/dlm_v0.0506 && bash verify_all.sh     # ~6m25s, exit 0, DECOMP-BASIS-GRID-ALL-PASS
