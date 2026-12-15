# Release 0.0507 — torus axis fix, sp-mod negative branch, pref-driven ordering, mixed-goal limit

## Fixes from the 0506 review
1. **torus2 axis mismatch** (`src/dlm/spatial.l`): `t2-at`/`t2-set` wrapped `i` by `w` and `j` by `h`;
   `g2-idx` uses `i·w + j` with `i ∈ [0,h)`, `j ∈ [0,w)`. Swapped to `(mod i h)` / `(mod j w)`.
   Gate additions on a non-square 2×3 torus: `SP-TOR2 (x x x x)`, `SP-TOR2B (y y)`.
2. **sp-mod negative branch** was additive recursion; large negative inputs could hit Maru's depth
   guard. Now `a < 0 → (let ((r (mod (- a) n))) (if (= r 0) 0 (- n r)))`, positive branch uses
   integer division. `SP-MODNEG (2 0 700)`.

## Weight contract closed
- Verdict observations become kernel facts `verdict(cell, task, "accept"|"reject")` (24 facts);
- `pref(cell, score)` atoms are computed **from the closure** and loaded as facts
  (`W-KCLOS 24`, `W-PREF 6`, `W-PREF-IN-CLOSURE (4 -4)`);
- ordering reads `pref` atoms from `(pv-closed)` (no more direct use of the raw verdict list):
  `W-ORDER (5 0 1 2 3 4)`.

## Mixed-goal distribution (multi-goal limit)
Cell 3 is now a sibling rule `sib(X,Z) <- parent(Y,X), parent(Y,Z)`; chain tasks and star-shaped
sibling tasks have separate prohibited sets.
- chain training: accepts only cell 5 → `W-SCORES ... (5 4)`, order `(5 0 1 2 3 4)`
- sibling training: accepts only cell 3 → `W-SCORES-SIB ... (3 4)`, order `(3 0 1 2 4 5)`
- held-out mixed (2 chain + 2 sibling):
  | ordering | attempts |
  |---|---|
  | global weights (trained on chains) | **12** |
  | static row-major | **20** |
  | conditional (per-family weights) | **4** |

So a single global cell weight cannot branch by task family (12 vs 4): the weight must be
**conditioned on a task feature** — the [C]-axis direction.

## Verification
Agent 62 gates (`G-SPATIAL`, `G-WEIGHT` updated), `V0507-ALL-PASS`, `V0507-TLS-ALL-PASS`,
`V0507-LANG-ALL-PASS`, `V0507-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
