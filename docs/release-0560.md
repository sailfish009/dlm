# dlm 0.0560 — corrected 0559 routing + experiment 2 (3D topology falsification)

## 0559 correction
- Fixed `vcell-insert-sorted` in `src/dlm/cond_routing.l`: descending insertion now
  preserves order and length ≤ k (reverse bug removed); added independent full-sort/top-K
  oracle `CR-SORT (true true ((100 . 10) (90 . 5) (80 . 7) (70 . 3) (60 . 8)) 5)`.
- Re-partitioned coarse blocks to template (head,shape) zones (28 blocks, each template in
  one block, 6 body-predicates × 72 contexts) to remove duplicate saturation across top-B
  blocks.
- Replaced interpreted vector dot with Maru v0.0002 native `mb-grid-dot-q16` using a 5×8B
  packed scratch record; added `G-COND-TIMING` separating routing-only vs kernel verdict time:
  observed `COND-TIMING base_ms=218.1 route_total_ms=2301.3 route_ms_per_call=115.06 kernel_total_ms=2513.1 kernel_ms_per_call=50.26`
  (wall-clock Python measurement, baseline channel load subtracted).
- Corrected measurements (`G-COND-ROUTING`):
  - ID (6): static (34,2), scalar (14,6), vector (**6,6**), random (48,0).
  - Size OOD (4): static (25,1), scalar (11,4), vector (**4,4**).
  - Noise OOD (2): static (16,0), scalar (4,2), vector (6,2).
  - Vector ID/SIZE recall@8 no loss and fewer attempts than scalar; noise recall 2/2 with
    attempts 6 vs scalar 4 under the new block partition (old-layout prediction not met;
    recorded as observed). 1659 misdiagnosis retracted in `docs/release-0559.md`.
  - Checkpoint 435,536B save/load and route equality true.

## Experiment 2: 3D topology falsification (`src/agent/test_topo.l`, `G-TOPO`)
- Model: 4×7×6=168 VCELLs (x=head, y=shape, z=body predicate); train 6 tasks ×168
  templates = 1,008 kernel verdicts, updating three arms from the same labels:
  - Flat: independent cell weights, no propagation.
  - 3D-Topo: 6-neighbor Manhattan-1 propagation in natural 3D coordinates, half weight
    (32768 scale) vs self (65536).
  - 3D-Shuffled: identical propagation algorithm with deterministic permutation (seed 4242)
    of template→coordinate assignment.
- Held-out transfer tasks (target template not directly trained, 1-step neighbor, kernel
  acceptance preverified): chain target 28 (z+1 body-predicate ancestor), star target 53
  (z+1), revstar target 14 (shape y-1).
- Result (`TP-*`):
  - `TP-TRAIN (10 1008)`;
  - first-accept within K=8: Flat `(10 2 10 (1 1 8))`, Topo `(10 2 10 (1 1 8))`,
    Shuffled `(24 0 24 (8 8 8))`;
  - target ranks (among 168): Flat `(31 2 19)`, Topo `(14 4 56)`, Shuffled `(137 62 23)`.
  - **Verdict: hypothesis REJECTED.** 3D-Topo has no advantage over Flat in first-accept
    attempts/recall (target rank improves on chain 31→14 but worsens star 2→4 and revstar
    19→56; propagation of negative verdicts dominates); 3D-Shuffled is worse. 3D coordinates
    currently act as index/visualization; generalization power must come from feature
    vectors/structural sharing (declared in the pre-registration).
- Observed times (Python perf_counter): test_cond_routing ~89s, test_topo ~24s;
  route-only ~115ms/call vs kernel verdict ~50ms/call (G-COND-TIMING).

## Verification
- `cd /research/dlm_v0.0560 && bash verify_agent.sh` -> `V0560-AGENT-ALL-PASS`
  (`G-COND-ROUTING`, `G-COND-TIMING`, `G-TOPO` + all previous DLM gates).
- `bash verify_all.sh` -> `V0560-ALL-SUITES-PASS` (external Maru at
  `/research/maru_v0.0002`).
