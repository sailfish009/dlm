# DLM 0.0429 — deductive learning on a native Maru + LLVM IR stack

DLM is a research program that dismantles the transformer, the reference *inductive* learner, and
rebuilds its components in the *deductive* direction. This tree is the latest milestone of that
track. It is **not** a general-purpose theorem prover: every claim below is backed by a re-runnable
gate in `verify.sh`, and every earlier illusion that failed an audit was retired rather than kept.

The current focus is not "beating induction". Induction and deduction are different paradigms with
different resource profiles. The axis measured here is: **can the deductive mechanisms
(amortized deduction, violation-pressure, epsilon-pruned identification, schema anti-unification)
be separated and made to work without gradients, without accelerators, and without external
labels?**

## Resource contract

| Component | Implementation |
|---|---|
| Kernel, identification, schemas, curves | **Maru (`.l`) + LLVM IR** (`C -> clang -S -emit-llvm -> opt -> llc`) |
| Web search / data download | **Python only** (stdlib adapters; Maru cannot fetch web data) |
| Accelerators | **none** — no torch, no numpy, no GPU on the gate path |
| Determinism | `-O0/-O2/-O3` outputs are **byte-identical**; seeds are fixed |

Maru supports self-hosting, so the long-term goal is to move most of the remaining Python
functionality into Maru itself.

## Milestone verdict (0.0374 -> 0.0403)

| Axis | Result (gate) | Boundary / negative |
|---|---|---|
| **Base movement (0.0403)** | **Non-conservative axiom revision under fixed observations**: search adds a guard to the rule, recovering the hidden guard (`class(x)!=0`): `O+` **86/86**, `O-` violations **0/34**, unseen pairs **81/81**; **55 retraction receipts + 146 preserved derivations = all 201 base consequences**, recomputed independently in Maru | Exception-table memorisation matches the observations (86/86, 0/34) yet stays at **60/81** on unseen pairs with **DL 36 vs 4**; rule retraction alone gives **O+ 0/86**. Unseen 81/81 is *consequence agreement* with a by-construction semantics, **not** inductive generalisation |
| Amortized deduction (S1) | **Measured two-arm comparison**: doubling tables answer **300 unique queries** with **3 table builds / 0 BFS** while the pure-kernel arm runs **300 BFS calls** (counters parsed by the gate, `ND-AMORT-PASS`) | Amortizes *consequences*, not hypotheses |
| Violation pressure (lambda) | **Breakout 161 vs min-conflicts 1085 steps** (6.7x); infeasible instance 3 vs 5 violations (`ND-PDB-PASS`) | Lambda is *history*, not blame (0.0369: top-3 0.33) |
| Scale + noise | epsilon-soft hitting set: **13x (n=64), 4.5x (n=128)** full-wall (`ND-SCALE-PASS`) | n=128 gain shrinks: scoring dominates |
| Identification (3-valued) | Active + Bayesian posterior: **5/5 confirmed, 0 false confirms**, 14-19 queries (`ND-IDF-PASS`) | Hard epsilon: 3/5 false confirms (recorded negative) |
| Schema extraction | Anti-unification: `ND-SCHEMA-PASS`; **ledger** (`ND-LEDGER-PASS`): theoretical table **labels=assumed** (break-even 120, net -20/+80/+280 — constant arithmetic, unit-invariance is structural), plus a **measured arm** fed by actual predicate-evaluation counts from `schema.c` (unit=optest). Promotion gate = slope>0 AND terminal>0, with negative controls (saved<=0 must not promote) | Below break-even, compression is a losing cache |
| Scale (scissors) | `ND-SCISSORS-PASS`: threshold gate — ledger net **-56 -> +136** for n=64 -> 256, wall speedup **>30x at n=256** (typical runs ~31x -> ~84x; wall varies run-to-run, the gate checks thresholds, not literals) | Cold path is O(n^4): n<=256 is the measurement ceiling |
| Representation diagnosis | `ND-DIAG-PASS`: cost CV 0.185-0.475 in every family (signal exists); tree has the highest CV (0.475) and the lowest 2-hop activation (0.076) | Tree failure is a **representation blind spot**, not a topological limit |
| Policy ledger | `ND-PLEDGER-PARTIAL` (median of 5 runs, unit **ms**): randdag **net_med > 0** (~+0.4ms), grid/tree **net_med < 0** (~-1.5/-3.0ms) at 400 tasks | **chain sign retracted**: |net_med| < 1ms is noise-level; the 0.0400 "+0.203ms gain" was a single-run sample |
| Coupling loop | `ND-COUPLING-NEG`: policy cuts expansions to **0.46x** of LIFO after one pass | Curve is flat (slope -0.001), signature library saturates at 9, extra feature gives **-2.0%** |
| Motif census (M1) | `ND-MOTIF-MIXED`: k95 = 3 (tree), 3 (grid), 12 (chain), **31 (randdag)** | Library saturation is a **task property** for tree/grid, a **feature deficit** for randdag |
| Contraction (M2) | `ND-CONTRACT-FLAT`: macro edges give new features (corr **0.310**, 40 signatures) | Extra search reduction only **1.9% / 1.7%**: contraction changes *what is seen*, not *how much must be searched* |
| Depth task (M3) | `ND-DEPTH-PASS`: library size **= d** (1..6), per-query speedup **4.88x** at d=6 | Growth is proportional to **task depth**; flat tasks saturate regardless of architecture |
| Representation transfer (T2) | Schema features transfer to **grid 26.9%** and **randdag 52.5%** (in-distribution 57.7%) | **tree 3.6%**: structure-fit condition still missing |
| Transfer / learning curve | Slope **-1.51 / -2.82**, tail **0.00 / -0.04** (`ND-CURVE-PASS`) | One-time **step**, then saturation: no continual learning |
| Evidence integral | Brier **1.000 vs 0.001** vs likelihood (`ND-INTEGRAL-NEG`) | Path-count measures saturate to 1/2 and lose discrimination |
| Idempotency (T1) | Boolean core **invariant** under path multiplicity m=1..16 (5/5·0·q15.8); real-sum core turns **confidently wrong** (5/5 false at m>=2) | Non-idempotent aggregation must not judge truth |
| Learned policy (T2) | Label-free policy cuts expansions **65%** in-distribution (125.6 -> 44.0); **both arms 160/160** against a <=6-hop oracle (0.0400's 159/160 was an oracle-semantics bug: unbounded reach vs bounded task) | OOD transfer **9.4%**: policy is a **within-distribution heuristic** |
| Semiring (T3) | C-self vs C-BFS **4960/4960** (labeled `C-self-vs-C-BFS`, all ordered pairs); **Maru independent parity on 992 ordered pairs incl. 496 unreachable** (negative coverage gate: fixture must contain >=496 `-1` answers); the same schema is **+80 (join unit) or -20 (hop unit)** | Compression claims must declare the cost unit and ledger |
| **Exploratory lemma selection (0.0402)** | **Measured selection loop**: with a fixed op budget, a library chosen by *executed marginal cost* answers held-out queries at **6,856 ops vs 17,920 (none) and 11,423 (budget-matched random)** — **40.0% better than the null arm**, 5/5 seeds (21.0–40.0%) | Selection **costs 182,405 ops to learn**; counting it, the zero-learning static rule (**8,157**) wins at this task size. Break-even needs **~28,000 queries of reuse** (≈13,000 with 100-query sub-sampling). Best single-shot improvement over the best static rule: **8.2%** |
| **arity-2 (two premises, 0.0402)** | **One lemma per premise**: marginal buys |B|/|C| = **1/1** and reaches **22,729**; a family-blind ranking over-buys (6 lemmas, 4/2) for 27,008 and a budget-matched random library pays 15,438 in materialisation for 34,465 | Greedy traps at d=5 mid-budget (worst **60.7%** regret vs a *greedy* oracle over 108 configurations) |
| **Cost verified independently (0.0402)** | Maru recomputes every derivation/tables op count: eval **7,098 = 7,098**, materialisation **1,059 = 1,059**; arity-2 lemmas checked exhaustively (3,083 + 2,961 rows) | arity-2 query checks are a **40/200 sample**; the cost *definition* (bit expansions) remains a modelling choice |
| Independent verification | 9 mutant families rejected (certificate, answer, R, S, ID, AU controls, curve, duplicate edges, distance) | Checkers are non-vacuous by construction |

## 0.0429 change set — kernel-gated selection (Phase 9-11)

This milestone keeps the whole tree CPU-only (`clang` C harnesses and NumPy; no GPU, no torch on
the gate path) and adds one mainline-selection mechanism behind an environment gate that is
**off by default**. Every claim below is a *lab* measurement with a pre-registered gate; judging
used DLM's own coordinates only, and numbers from the reference implementation are cited as
motivation, never as a criterion.

| Item | Verdict | Measured in DLM coordinates | Boundary |
|---|---|---|---|
| **`CI_FIXPOINT` (active query + reselect)** | **adopted, default 0** | With the gate off, output is byte-identical to 0.0427 (diff 0); with it on, 44 lines change and the `gen_all` arm improves `mask_exact` **1/20 -> 8/20**, `pair_err` **273 -> 129**, consistent candidates 14 -> 3 | The same lab arm loses to a *single-shot* policy at equal observation spend (#291, #297), so the gate stays off |
| Active disagreement query (QBC) | adopted (lab) | Uniform +3 observations: cs=2 exact **27 -> 39** at equal spend (120/120); with no-good rewinding `unsound` **0.175 -> 0.025**, recovery **0.762 -> 0.963** | Concrete-ceiling (40/40) needs 8 observations/world, 4x the +3 cost (#298) |
| Fixpoint elimination loop | **rejected** | Dominance pass: cs=1 **2/40**, cs=2 **18/40** vs single-shot **39/26**; pass curve p=1/2/4/8 flat at 18/40 while spend rises 40 -> 67 | The literal "remove only observation-contradicting candidates" rule is vacuous here: the selector already applies that filter (#297) |
| Asymmetric soundness loss (8x/32x) | **rejected** | 6-feature logistic **14,490 -> 16,364 -> 35,706**; MLP h=4 **13,813 -> 16,699 -> 39,439**; no arm wins 3/4 `ext` slices | Kernel labels are exact, so the noise-suppression channel this weighting exploits is absent (#284) |
| Collapse (inconsistent-kernel) head | **rejected as non-discriminative** | Noisy coordinates (k in {0,1,2}): collapse rate 0.000 / 0.963 / 1.000; the head reproduces the constant rule `k>=1` exactly (tp/fp/fn/tn 157/3/0/80) and degenerates to always-positive when `k` is removed | `ktol=1` routing itself does recover 157/157 collapses (#294, held) |
| Homogeneous seed ensemble | **rejected** | Bootstrap 5-seed **14,526** vs single **14,490**; initialization-seed 5-seed **14,491** vs **14,487**; 1/4 `ext` wins in both | Diversity is not the binding constraint; the 6-feature model is saturated (#286, #295) |
| Abstention reallocation / 2-stage | **rejected** | Reallocation at equal spend: cs=1 **0**, cs=2 **+3**; concentrated 2-stage **21 -> 24**/40 at 0.50 observations/world | Uniform allocation beat concentrated allocation three times (#280, #287, #288) |

Two corrections are part of the record: the earlier `113/120` spend was an index bug in the budget
allocator (`w < rem` instead of an abstention counter; fixed, now 120/120, #277/#278), and an earlier
"fixpoint +5" was re-attributed to the extra observations rather than the loop (#292).

## Three-gate re-adjudication

| Gate | Verdict | Evidence |
|---|---|---|
| 1. Causal loop | **Pass** | 0.0349-0.0355: guarded 1.00 > edge 0.65 > unguarded 0.50 |
| 2. Component separation (grammar, amortization, lambda, identification) | **Pass** | 0.0356-0.0378: each principle isolated by ablation |
| 3. Noise + scale **dual advantage** | **Conditional** | Call/accuracy/certificate advantage holds; wall advantage is scale-dependent (4.5x at n=128) |

## What is established, honestly

- **Deduction determines consequences; it does not determine hypotheses.** Identification needs
  observations, and the stopping rule must be *confidence* (posterior 0.95), not consistency
  (0.0370 -> 0.0378, re-derived on the native stack).
- **Lambda pressure is gradient-independent**: a discrete breakout weight reproduces the
  primal-dual benefit with no autograd.
- **Compression pays only past a break-even** (60 facts here); the earlier "compression is more
  expensive" observation (0.0373, 318 vs 242 nodes) was an accounting artifact plus sub-break-even
  scale, not a property of compression.
- **The learning curve is a step, not a decay**: the schema covers the whole domain, so there is no
  further learning signal. Growth requires new domains / new arity.
- **Idempotent aggregation is a precondition for truth judging**: under path multiplicity the boolean
  core is bit-for-bit invariant while the real-sum core becomes confidently wrong.
- **A label-free learned policy is possible but does not transfer** (65% in-distribution, 9.4% OOD),
  so it is a heuristic over a sound core, not a new learning species.
- **Compression verdicts are unit-invariant only under a consistent ledger**: converting the
  extraction cost into the declared unit and charging a matching overhead makes the break-even
  **120 facts in every unit** — this is a *structural property of the assumed cost table*
  (all terms scale by the same conversion), labeled `assumed` since 0.0401. The measured arm
  (actual predicate-evaluation counts, unit=optest) is reported separately.
- **Schema promotion is gated quantitatively**: promote only if net grows with n (slope>0) and
  net > 0 at the largest n, in every declared unit. The 0.0400 gate contained a vacuous
  disjunction (`n1>=0 || n2>n1`); 0.0401 removes it and adds negative controls (saved<=0 cost
  tables must yield promote=0).
- **The policy works once and then plateaus**: 54% fewer expansions than LIFO, flat learning curve,
  and a schema-signature feature that adds nothing. The system is therefore a **set of parts**
  (idempotent core + one-shot policy + schema library), not a self-reinforcing structure.
- **Representation, not computation, is the current bottleneck**: where cost variance is largest
  (trees), the 2-hop features are silent, so better structural features are the next lever.
- **Deductive growth is proportional to task depth**: on a flat reachability task the schema library
  saturates at 9 regardless of the architecture; on a layered task (depth d) the same kernel grows
  a library of size d and cuts per-query work by about d-1. Saturation is a property of the task,
  not of the learner.
- **Contraction alone does not compress search**: macro edges enrich the feature space (corr 0.31,
  40 signatures) but leave expansion counts unchanged (1.9%), because the forward search already
  runs near the minimum on these graphs.

## 0.0402 follow-ups (response to /research/code-review-0401.md)

| Finding | Fix | Discriminative probe |
|---|---|---|
| P1 DEPTH arm printed closed-form work/speedup unlabelled | output now `DEPTH labels=model ... src=formula lib_size_src=construction`; the gate rejects a `labels=measured` line | reverting the label → `ND-DEPTH-LABEL-FAIL` |
| P2 `policy2.c` scored itself against LIFO | independent oracle `p2_ground` (BFS ≤ DMAX on the base graph); `P2-CAPBOUND n=0` printed | 20% oracle corruption → accuracy 72–85% (`ND-POLICY2-SENSITIVE-PASS`) |
| P3 boolean semiring had no negative pairs | `bool_pos/bool_neg` printed (2480/2480 of 4960); pass requires `neg>0 && pos>0` | `-DALWAYS_TRUE` construction → `SEMIRING-C-FAIL` (2635/4960) |
| Review's F7 unit claim (my own) | accepted as wrong: `ms()` returns milliseconds; the real defect was single-sample sign instability | median-of-5 protocol retained |

## 0.0401 audit fixes (response to /research/code-review-0400.md)

| Finding | Fix | Discriminative probe (all exit 1 / FAIL as required) |
|---|---|---|
| F1 literal `kernel_bfs=0` | Real BFS arm in `amort.l` (`am-bfs-reach`, counter), table-build counter in `am-compose`; gate parses counters and checks numeric relations | zeroing the BFS counter -> gate exit 1 |
| F2 tautological C check (`>=0`) | C cross-checks BFS vs independent Boolean doubling; `--verify` re-computes every fixture answer | all-300-answers-flipped -> `AMORT-C-VERIFY-FAIL`; blocked-ignoring BFS mutation -> `AMORT-C-FAIL` (250/300) |
| F3 300 queries = 16 unique | N=20 graph, bijective query map `(131k+17) mod 400`: **unique=300**, gate checks unique>=250 | oracle recount: unique=300 |
| F4 `#define` ledger presented as measurement | theoretical table labeled `assumed`; measured arm fed by `SCHEMA-OPS` instrumented counts; vacuous promotion disjunction removed; negative controls | saved<=0 controls promote=0; fixture net tamper -> Maru `LEDGER-PARITY-FAIL` |
| F5 2480 self-comparison read as kernel parity | labeled `C-self-vs-C-BFS`; Maru parity extended 20 -> 496 -> **992 ordered pairs (496 unreachable)** after the negative-coverage probe: with a<b-only pairs an always-reachable implementation passed 2480/2480 | always-true bool mutation -> 2480/4960 FAIL; Maru never-(-1) mutation -> 496 bad, PARITY-FAIL |
| F6 policy grep satisfied by other arm | root cause fixed (oracle now <=6-hop, matching the task); greps anchored per arm, both 160/160 | reverting oracle to unbounded -> 159/160 -> gate exit 1 |
| F7 PLEDGER single-run wall numbers | median-of-5 protocol, unit ms explicit, min/med/max shipped; gate re-checks median signs; **chain sign claim retracted** (noise-level) | fabricated grid-positive median -> gate exit 1 |
| F8 torch-free = source grep only | source grep + `ldd` on every native binary + **poison python shim** on PATH (any python call leaves a marker and fails); PDB mutant rewritten in awk (gate path is Python-free) | injected `python3` call -> `ND-PYTHON-GATE-FAIL`, exit 1 |

Note on F7's unit claim: `policy_ledger.c`'s `ms()` already returned **milliseconds**, so the
0.0400 README "+0.203ms" was unit-correct; the real defects were single-run sampling and the
unstable chain sign (one of five reruns flipped it negative). Both are fixed by the median protocol.

## Verification

```bash
cd /research/dlm_v0.0429
./verify.sh                              # fast gate: native gates + fast legacy regression
./verify_nightly.sh                      # nightly: fast + full W1C/PB + fresh seeds + heavy history
bash experiments/nativeded/run.sh        # native stack incl. lemma_select (~8m27s)
bash experiments/lemma_select/run.sh     # selection experiment only (23 gates, ~7m30s)
```

Environment: `OMP_NUM_THREADS=1`, `MKL_NUM_THREADS=1` are exported by `verify.sh` (torch is only
used by retired research snapshots outside the native gates).

## Layout

- `experiments/nativeded/` — native deductive stack
  - `src/ded.c` closure + path certificates, `src/check.l` Maru replay
  - `src/amort.c` / `src/amort.l` amortized deduction (doubling tables)
  - `src/pdb.c` / `src/pdb_check.l` constraint satisfaction (breakout vs min-conflicts)
  - `src/scale.c` / `src/scale_check.l` epsilon-soft hitting set (n=64/128, 5% noise)
  - `src/idf.c` 3-valued identification (confirmed / undetermined / unexplainable)
  - `src/schema.c` / `src/au.l` ternary anti-unification + extraction-cost accounting
  - `src/curve.c` transfer and learning-curve measurement
  - `src/idem.c` idempotency A/B under path multiplicity (T1)
  - `src/policy.c` label-free search policy, in-distribution vs OOD (T2)
  - `src/semiring.c` + `src/dist_check.l` boolean vs tropical (T3)
- `experiments/lemma_select/` — 0.0402 exploratory lemma selection (`REPORT.md`, `docs/release-0402.md`)
  - `src/lemma_select.c` 12 arms (none / formula / measured / marginal / beam-3 / static / structural / random / all)
  - `src/ls_check.l` Maru checker: lemma content + completeness, answers, derivations, op counts
  - `src/arity2.c` + `src/ar2_check.l` two-premise task (two relation families) and its Maru checker
  - `src/policy2.c` representation decomposition across OOD families (T2 follow-up)
  - `src/ledger.c` + `src/ledger_check.l` conservative cost ledger and promotion gate
  - `src/scissors.c` ledger-vs-wall scaling (n=64..256)
  - `src/tree_diag.c` + `src/diag_check.l` representation diagnosis (cost CV vs feature activation)
  - `src/policy_ledger.c` policy cost accounting (feature build + scoring)
  - `src/coupling.c` self-reinforcement loop test (schema signature -> policy -> new schemas)
  - `src/motif.c` + `src/motif_check.l` motif census (how many reusable patterns the task contains)
  - `src/contract.c` contraction / re-representation test (macro edges, cost-preserving vs amortized)
  - `src/depth3.c` + `src/depth_check.l` layered task: library size and work versus depth
- `experiments/class_invent/` — 0.0428-0.0429 kernel-gated definition selection
  - `src/ci.c` candidate grammar, `pick_gen`/`pick_main`, `pick_extent`, `CI_FIXPOINT` (off by default)
  - `src/ci_check.l` Maru replay of the emitted selection state
- `experiments/{setlabel,basis_port,triple_port,extent_sel}/` — selection, k-tolerant, 3-literal and extent arms
- `src/dlm/` — kernel (inference, proof, index join, DRed, invention) and language boundary
- `tools/` — earlier deductive experiments (TD1-TD13, depth, W1, NAF, loop v0, mechanism checks)
- `adapters/` — Python stdlib adapters retained **only** for web data acquisition
- `docs/release-03xx.md` — per-release gates and boundaries

## Notes

- All native results are CPU-only, deterministic, and small-scale synthetic domains. Scale, noise,
  and real web data remain the open frontier.
- Labels are disallowed inside the deductive loop; the kernel is used as an external verifier only.
- Anti-unification is alpha-invariant (`dp = 0`) and subsumption-checked (20/20) with negative
  controls (3/3 rejected).
