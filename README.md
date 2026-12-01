# DLM 0.0348 — label-0 deductive learning: pillars, mechanism gates, integrated loop v0

This tree is the latest milestone of the deductive-learning track. It is **not** a general-purpose
logic engine: every claim below is backed by a re-runnable gate in `verify.sh`, and every previous
illusion that failed the audit is retired rather than kept.

## Milestone verdict (0.0270 → 0.0348)

| Axis | Established (verified) | Boundary / negative | Open wall |
|---|---|---|---|
| Label-0 deductive pillars | Top-down generation (TD1); lemma compilation (symmetry 10,078→1 node, doubling L=7 reaches n=64 at 1.00); conflict-driven schema revision (TD3); concept invention and transfer (TD5/TD7); active discrimination to an alpha-equivalence class (TD13); single defeasibility resolver (TD8) | Small scale (n<=16, binary relations, no noise) | Real data, multi-arity relations, noisy observations |
| Mechanism gates | `mech_check.py` reproduces and blocks three failure modes: missing clamp (NaN), wrong inverse permutation, symmetric predicate rule | — | Six pre-audit illusions retired |
| Continuous relaxation on a cliff | Genuine cliff (shallow survivors = 0): one continuous snap beats beam with budget 64 (3/3 seeds) | At beam budget 256 the beam finds exact P* (256 calls, 0.04s); the 3-literal minimum is not identifiable | Minimality criterion (MDL or more observations) |
| Top-down constraint generation | Total orders n<=16: 1.00 with zero repair steps | Collapses from n=32 (boundary 16 < n < 32); partial-order recovery fails | n >= 32; partial-order reformulation |
| Integrated loop v0 | Generation -> invention -> compilation, 3/3 stages in one state; n=64 reach at T=4: doubling 0.97 vs edge-only 0.65 | Compilation operator is hand-specified; no causal link from invented concept to operator | Connect invention to operator selection |

## Verification

```bash
cd /research/dlm_v0.0348
./verify.sh            # fast gate: TD1-TD13, DEPTHG, W1A, W1C smoke, NAFM, MECH, LOOPV0
./verify_nightly.sh    # nightly: fast + full W1C, NAFF 3 seeds, PB full, fresh W1/W2b
```

## Layout

- `tools/` — deductive experiments (TD1–TD13, depth, W1, NAF, loop v0, mechanism checks)
- `src/dlm/` — kernel (inference, proof, index join, DRed, invention) and language boundary
- `experiments/` — fixtures and Maru-side independent checks
- `docs/release-03xx.md` — per-release gates and boundaries (Korean narrative, English markers)

## Notes

- All results are CPU-only, deterministic seeds, and small synthetic domains. Scale, noise, and
  real data remain open.
- Labels are disallowed inside the deductive loop; the kernel is used as an external verifier only.
