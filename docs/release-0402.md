# DLM 0.0402 — exploratory lemma selection (first measured selection loop)

This release has two parts:

- **A. Inherited fixes** from the 0.0401 review (`/research/code-review-0401.md`): three labelling and
  oracle defects closed, one of the reviewer's findings corrected.
- **B. The first experiment in this line where the learner chooses *what to compress***. 0.0374–0.0401
  built lemma libraries *by construction* (`lib = d`, layer names). 0.0402 makes selection a measured
  object with null arms, held-out cost, learning-cost accounting and an independent checker.

Everything is re-runnable: `experiments/lemma_select/run.sh` (23 gates, ~7.5 min) and
`experiments/nativeded/run.sh` (8m27s) both end in `PASS`; `verify.sh` composes them.

---

## A. Inherited fixes (P1–P3)

| # | Defect (0.0401) | Fix | Negative control |
|---|---|---|---|
| P1 | DEPTH arm printed closed-form work/speedup with no label | output now `DEPTH labels=model ... src=formula lib_size_src=construction`; gate rejects `labels=measured` | restoring the unlabelled line → `ND-DEPTH-LABEL-FAIL` |
| P2 | `policy2.c` scored itself against LIFO (`ref=solve(a,b,-1)`) | independent oracle `p2_ground` (BFS ≤ DMAX on the base graph), `P2-CAPBOUND n=0` printed | 20% oracle corruption → accuracy 72–85% (`ND-POLICY2-SENSITIVE-PASS`) |
| P3 | boolean semiring had no negative pairs | `bool_pos/bool_neg` printed (2480/2480 of 4960), pass requires `neg>0 && pos>0` | `-DALWAYS_TRUE` construction → `SEMIRING-C-FAIL` 2635/4960 |

Reviewer correction accepted: the "1000× unit error" claim about the 0401 policy ledger was wrong
(`ms()` returns milliseconds); the real defect was single-sample sign instability, already fixed.
Also corrected: the 0401 semiring finding (zero negative pairs) described the tree *as audited*; the
0.0401 source had been updated to all-ordered-pairs (4960/992) afterwards. 0.0402 adds the missing
controls rather than repeating the claim.

---

## B. Lemma selection: question, design, result

### Question

With a fixed budget (in executed ops), does a lemma library chosen from **training task structure**
reduce **held-out** deduction cost more than a budget-matched random library?

### Task

64 nodes, `d` layers, layer density `2 + k%4` (heterogeneous, as in real KBs). A query `(a,b,k)` asks
whether `b` is reachable from `a` through layers `1..k`, `k ∈ {d-2,d-1,d}`. Candidates are interval
products `L(i,j) = B_i∘…∘B_j`; materialising one costs `j-i` joins. The cost unit is an **op counter**
(bit expansions), independently recomputable by the Maru checker from the emitted sets.

### Arms

`none`, `greedy-formula` (static score), `greedy-measured`, `greedy-marginal` (measured marginal on train,
stops when marginal ≥ 0), `greedy-lookahead` (beam-3), `greedy-prefilter` (static top-K then measured),
`greedy-structural`, `greedy-static`, `greedy-static2` (Π-degree model), `greedy-g-oracle` (greedy on
held-out, not deployable), `random-budget`, `all` (ceiling).

### Held-out results (d=6, budget 1,200, seed 0)

| Arm | lib | mat | held-out | total |
|---|---|---|---|---|
| none | 0 | 0 | 17,920 | 17,920 |
| formula | 5 | 1,059 | 7,098 | 8,157 |
| measured | 4 | 1,041 | 7,856 | 8,897 |
| **marginal** | 2 | 1,180 | 5,676 | **6,856** |
| lookahead (beam 3) | 2 | 1,180 | 5,676 | 6,856 |
| random (budget-matched) | 3 | 1,184 | 10,239 | 11,423 |
| all (15 lemmas) | 15 | 33,939 | 0 | 33,939 |

Five seeds: **marginal 7,623** (6,833–9,545), formula 8,308, measured 8,784, random 11,711, none 18,375.
Marginal beats the null arm in **5/5 seeds** (21.0–40.0%) and formula in **4/5**. `all` is *worse* than
`none`: amortisation can lose.

### What the selection rule is worth (decomposition)

| Rule | Information used | mean total | vs random |
|---|---|---|---|
| random | none | 11,711 | — |
| structural | support × length | 11,708 | 0% |
| static (linear) | + edge count | 14,847 | −27% |
| static2 (Π-degree) | + degree product | 8,308 | +29% |
| **marginal** | **executed marginal** | **7,623** | **+34.9%** |

`static2` equals `formula` exactly: the formula rule *is* the Π-degree static model. The measured rule
buys the remaining **8.2%** over the best static model (4/5 seeds). A wrong static model is worse than
random.

### Learning cost, and the break-even that changed the verdict

Selection is not free: evaluating candidates on training queries costs real ops (`select_ops`).
d=6/1,200/seed 0:

| Arm | held-out | select_ops | learn_total | break-even vs formula |
|---|---|---|---|---|
| formula | 8,157 | 0 | 8,157 | 0 |
| marginal | 6,856 | 182,405 | 189,261 | **~28,000 queries** |
| lookahead | 6,856 | 371,879 | 378,735 | ~57,000 queries |

Executed crossover (table in `REPORT.md` §G16): formula wins up to 6,000 queries; marginal first wins at
30,000. So at this task size (200 queries) **the best arm is the zero-learning-cost static rule**, and
the measured rule needs ~150× reuse. Training-query sub-sampling (`--sample 100`) keeps the identical
library in 3/3 seeds at 51% of the selection cost, pulling the break-even to ~13,000.

### Where greedy is not optimal

Grid of 108 configurations (d × budget × seed): greedy-marginal matches the greedy oracle in 101, is
≤ random in 104, worst regret **60.7%** (d=5, budget 1,400). Beam-3 closes the d=5 trap (d=5, budget
≥1,000: 6/6 non-worse, mean 5,327 → 4,619) and beats the *greedy* oracle in 4/9 configurations — which
means the "oracle" was myopic, so the regret figures above are lower bounds.

### arity-2: two premises

Two relation families `B, C`; a query needs `b ∈ ΠB(a) **and** b ∈ ΠC(a)`. d=6, budget 1,200:

| Arm | lib | B/C split | mat | held-out | total |
|---|---|---|---|---|---|
| none | 0 | – | 0 | 39,510 | 39,510 |
| formula (family-blind) | **6** | 4/2 | 1,187 | 25,821 | 27,008 |
| **marginal** | **2** | **1/1** | 1,190 | 21,539 | **22,729** |
| random | 3 | 2/1 | 15,438 | 19,027 | 34,465 |

The measured rule buys **one lemma per premise**; the family-blind ranking over-buys. Library size
ladder for d=5..8: 1, 2, 2, 4 with split 0/1 → 1/1 → 1/1 → 2/2.

---

## Independent verification (Maru)

| Check | Scope | Result |
|---|---|---|
| eval ops recomputed from derivations | 200/200 queries | 7,098 = 7,098 |
| materialisation ops recomputed | 5/5 lemmas | 1,059 = 1,059 |
| arity-2 lemmas (content + completeness) | 3,083 + 2,961 rows | pass |
| arity-2 queries / derivations / ops | 40/200 sample | pass |

Mutants rejected: false lemma row, deleted lemma row, flipped answer, out-of-library derivation piece,
inflated op count (single-family), and the same five for arity-2.

---

## Claims retired in this release (self-corrections)

1. **"regret 0"** (iteration 6) → conditional: 101/108 configurations, worst 60.7%.
2. **"held-out oracle"** (iterations 7–8) was a *greedy* oracle; beam-3 beats it in 4/9 settings, so
   regret numbers are lower bounds. Field renamed `held_g_oracle`.
3. **"measured arm's gap was the price of robustness"** (iteration 3) → it was an accounting bug
   (materialisation double-counted); with correct marginal accounting the measured arm wins at d=6.
4. **"break-even 3,297 queries"** (iteration 9) was measured against `none`; against the actual
   alternative (best static rule) it is ~28,000.

---

## Boundaries (what this release does not claim)

- The **cost definition** (bit expansions) is a modelling choice. Maru verifies the arithmetic, not that
  the unit is the right cost.
- Regret is 0 only at the operating budget `200·d` and small `d`; at d=5 mid-budget and d=7/budget 2,400
  greedy traps cost up to 60.7%.
- arity-2 Maru verification is a 40/200 query sample (interpreter cost); lemma tables are exhaustive.
- All tasks are synthetic interval-product families over random layers. No external KB, no natural text.
- Selection pays off only under reuse: ~150× task size at full sampling, ~65× with `--sample 100`.
- "Measured selection produces better libraries" (true) is stated separately from "measured selection is
  worth its cost here" (false at 200 queries).

---

## Run

```bash
cd /research/dlm_v0.0402
bash experiments/lemma_select/run.sh     # 23 gates, ~7.5 min
bash experiments/nativeded/run.sh        # 8m27s, includes lemma_select
./verify.sh                              # full fast gate
```

Markers: `ND-DEPTH-MODEL`, `ND-POLICY2-SENSITIVE-PASS`, `ND-SEMIRING-NEGCOV-PASS`,
`ND-LEMMA-SELECT-PASS`, `LS-G1..G19`, `V-0374-ND-PASS`.

---

## Next frontiers

1. **arity-3** — does "one lemma per premise" hold at three premises?
2. **Base movement** — revising axioms under fixed data (the second gap from the 0.0401 regrade).
   Requirement: each base change ships a witness (newly derivable fact + proof) and no previously
   proven fact loses its proof, or an explicit retraction receipt.
3. **Gate runtime** — `nativeded/run.sh` is now 8m27s; sample-based Maru verification needs a budget.