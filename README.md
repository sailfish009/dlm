# DLM 0.0381 — deductive learning on a native Maru + LLVM IR stack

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

## Milestone verdict (0.0374 -> 0.0381)

| Axis | Result (gate) | Boundary / negative |
|---|---|---|
| Amortized deduction (S1) | Doubling tables answer 300 queries exactly with **3 builds vs 300 kernel BFS** (`ND-AMORT-PASS`) | Amortizes *consequences*, not hypotheses |
| Violation pressure (lambda) | **Breakout 161 vs min-conflicts 1085 steps** (6.7x); infeasible instance 3 vs 5 violations (`ND-PDB-PASS`) | Lambda is *history*, not blame (0.0369: top-3 0.33) |
| Scale + noise | epsilon-soft hitting set: **13x (n=64), 4.5x (n=128)** full-wall (`ND-SCALE-PASS`) | n=128 gain shrinks: scoring dominates |
| Identification (3-valued) | Active + Bayesian posterior: **5/5 confirmed, 0 false confirms**, 14-19 queries (`ND-IDF-PASS`) | Hard epsilon: 3/5 false confirms (recorded negative) |
| Schema extraction | Anti-unification: **net +80** after extraction cost, break-even **60 facts** (`ND-SCHEMA-PASS`) | Below break-even, compression is a losing cache |
| Transfer / learning curve | Slope **-1.51 / -2.82**, tail **0.00 / -0.04** (`ND-CURVE-PASS`) | One-time **step**, then saturation: no continual learning |
| Independent verification | 5 mutant families rejected (certificate, answer, R, S, ID); plus negative AU controls 3/3 | Checkers are non-vacuous by construction |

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

## Verification

```bash
cd /research/dlm_v0.0381
./verify.sh              # fast gate (~6m55): native gates + fast legacy regression
./verify_nightly.sh      # nightly (~22m52): fast + full W1C/PB + fresh seeds + heavy history
bash experiments/nativeded/run.sh   # native stack only (~13s)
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
