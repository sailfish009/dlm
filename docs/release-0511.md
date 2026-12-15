# Release 0.0511 — a learned candidate-order ranker inside proof search

## Goal (0469's open question)
0469 measured that clause order alone changes `p-prove-probes` by up to **101×** (4 vs 406) and left
the ranker unwired. This release wires an integer linear ranker into `p-rule-candidates`
(`src/dlm/proof.l`) and compares it against static heuristics.

## Hook (`src/dlm/proof.l`)
- Globals `*rl-on*` (default false), `*rl-w*`, `*rl-facts*` (set by `p-prove`).
- Features of a candidate rule (4 ints): `(1, body-length, fact-supported literals, recursive?)`.
- `p-rule-candidates` sorts candidates by `dot(*rl-w*, feats)` when `*rl-on*`; ties keep the
  incoming order. With `*rl-on*` false behaviour is unchanged (all existing gates unaffected).

## Learning
- Training: for each goal, the "cost if this candidate is tried first" is measured by running
  `p-prove` with that candidate moved to the front; the winner is the argmin cost.
- Update (integer perceptron): if `argmax dot(w, f) != winner`, `w += f(winner) − f(pred)`.
- Trained over the 4 input orders (`O0..O3`) × depths 2,3 (then 4).
- Learned weights: **`(0 -1 1 -1)`** — prefer shorter bodies, fact-supported literals,
  non-recursive rules (base > rec > decoy).

## Held-out result (depths 5,6,7 × 4 input orders = 12 measurements)
| arm | total probes |
|---|---|
| input order, no ranker | 2140 |
| static H1: body length ascending | 1126 |
| static H2: fact support descending | 1168 |
| static H3: support desc + length asc | 316 |
| **learned `(0 -1 1 -1)`** | **316** |
| oracle order (O0) | 316 |

Per depth (sum over 4 orders): input 724/712/704 → learned **76/104/136** = exactly 4 × the O0
oracle (19/26/34). The ranker makes the search **order-insensitive** and reaches the best possible
ordering.

## Honest boundary
The learned linear ranker equals the best static heuristic (H3 = 316). On this corpus learning
recovers the weights that a hand-combined heuristic already provides; it does not beat it. What
learning adds is that the weights are produced from the kernel's own proof cost rather than
hand-picked — and both single heuristics (1126, 1168) are 3.6× worse, so the *combination* is what
matters.

## Gates
Agent 64 → 65 (`G-RANKER`). `V0511-ALL-PASS`, `V0511-TLS-ALL-PASS`, `V0511-LANG-ALL-PASS`,
`V0511-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
