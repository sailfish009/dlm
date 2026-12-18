# dlm 0.0559 — experiment 1: conditional Q16 feature vectors + 12,096-cell 2-stage routing

## Implementation
- `src/dlm/cond_routing.l`:
  - `DLM-VCELL` packed schema: `ws q16` (0558 scalar control), `w0..w4 q16` (conditional
    feature weights), `visits i32`, `hits i32`, `flag i32` (36 bytes/cell).
  - 3D arena `4 x 7 x 432 = 12,096` active cells: x=head (4), y=shape (7),
    z=body-predicate (6) + 6*context (72 context variants per semantic template);
    168 semantic templates (template id `x + 4*(y + 7*bz)`) each represented by 72
    context cells. All cells are active in the packed `flag`, bitset and integer hash.
  - `vcell-update-template!`: kernel verdict updates scalar `ws` (±1.0 Q16) and feature
    weights `wj` (±f_j*65536), visits/hits, across all 72 context cells of a template.
  - `vcell-score-template` / `vcell-score-array`: scalar score = `ws`; vector score =
    `sum_j w_j * f_j` for task feature `f=(1, n-2hop, max-out, max-in, n-edges)`.
  - `vcell-route`: stage 1 scores all 12,096 cells via 168 template scores, aggregates
    block-max over 64-cell blocks, picks top-B (B=8) blocks; stage 2 scans top-B blocks
    and picks top-K (K=8) distinct-template cells in descending score order. Candidate
    collection uses reverse/cons and top-K insertion (no O(A^2) l-append path).
  - `vcell-save/load`: atomic binary checkpoint via Maru `packed-grid-save/load`
    (native active-flag bitset rebuild); checkpoint file 435,536 bytes.
- `src/agent/test_cond_routing.l`: 12 training tasks (4 each chain/star/revstar) × 168
  templates = **2,016 kernel `admit-rule` calls** (kernel verdict is the only label);
  held-out tasks ID (6), size OOD (4), noise OOD (2); static, random (3 seeds), scalar
  (0558-style `ws`), vector arms; checkpoint save/load route equality; K/recall curve.

## Pre-registered hypothesis and result (falsified)
Hypothesis: conditional Q16 feature vectors rank accepted cells earlier than scalar
weights under the same K/budget, reducing kernel calls/attempts without recall loss.
Observed:
- ID (6 tasks): static `(att 34, hits 2, calls 34)`, scalar `(36, 6, 36)`, vector
  `(34, 4, 34)`; random 3 seeds each `(48, 0, 48)`.
- Size OOD (4): static `(25,1,25)`, scalar `(23,4,23)`, vector `(18,3,18)`.
- Noise OOD (2): static `(16,0,16)`, scalar `(12,2,12)`, vector `(4,2,4)`.
- Vector recall@8 dropped: ID 4/6 vs scalar 6/6, size 3/4 vs 4/4; noise 2/2 tied.
  First-accept positions on ID: scalar `(7 7 5 5 6 6)`, vector `(0 0 1 1 8 8)`.
- **Verdict: REJECTED.** Vector reduced raw attempts on size/noise but lost recall on
  ID/size; the pre-registered success criterion (no recall loss, lower attempts/calls)
  is not met. Cost/recall curve recorded: `CR-CURVE ((7 7 5 5 6 6) (0 0 1 1 8 8))`.
- Diagnosis (hypothesis for next iteration): target template is rejected on the other
  families and accepted on its own; with balanced 12-task features its linear vector
  score becomes negative (cross terms from shared constant/n-edges features), while
  scalar retains a usable per-template count. The 168-template expanded body-predicate
  family also adds rejection mass. Candidate space is still 72 context copies per
  semantic template, not 12k distinct rule hypotheses; multi-arity/mixed 2-literal
  bodies remain open.
- Training cost: 2,016 kernel calls; observed fixture runtime ~1m40s (channel load +
  training + 3 arms + random + curve + checkpoint), dominated by kernel verdict calls.
- Checkpoint: `CR-CP-SAVE 1`, `CR-CP-SIZE (435536 -2)` (`.tmp` absent),
  `CR-CP-LOAD (true 12096 ... )`, `CR-CP-ROUTE true`.
- 6-task preliminary run (before standardizing to 12 tasks matching 0558/0509) gave
  identical winning/recall ordering with half-magnitude weights; disclosed here.

## Gate / verification
- New gate `G-COND-ROUTING` in `verify_agent.sh` (asserts measured outputs and records
  hypothesis REJECTED). Existing DLM gates retained.
- Verified:
  - `cd /research/dlm_v0.0559 && bash verify_agent.sh` -> `V0559-AGENT-ALL-PASS`
  - `bash verify_all.sh` -> `V0559-ALL-SUITES-PASS` (external Maru at
    `MARU_ROOT=/research/maru_v0.0002`)
- Task-file note: 0559 pre-registered hypothesis failed; next iteration can either
  refine conditional weighting (normalization/class-conditional) or proceed to 0560
  3D topology falsification with the measured negative result retained.


## CORRECTION (dlm 0.0560 cross-check)
The 0559 rejection verdict was caused by a bug in `vcell-insert-sorted` (reverse missing:
the top-K list was returned reversed, dropping the highest item once length k was reached).
The earlier diagnosis "negative dot product / conditional weights failed to separate" is
retracted. Learned Q16 vectors did separate held-out targets correctly; the bug corrupted
routing. In `dlm_v0.0560` the sort invariant is fixed, a descending/full-sort oracle gate
(`CR-SORT true`) is added, coarse blocks are re-partitioned to template (head,shape) zones
to prevent duplicate saturation, and vector scoring calls native `mb-grid-dot-q16`.
Corrected measurements (dlm_v0.0560, `G-COND-ROUTING`):
- ID: scalar att=14 hits=6/6, vector att=6 hits=6/6 (positions all 1); static 34/2; random 48/0.
- SIZE OOD: scalar att=11 hits=4/4, vector att=4 hits=4/4 (positions all 1).
- NOISE OOD: scalar att=4 hits=2/2, vector att=6 hits=2/2 (recall preserved; attempts higher
  than scalar under the new block partition; this differs from the simulation prediction that
  assumed the old block layout).
- Checkpoint 435536B round-trip route equality true; separate timing gate `G-COND-TIMING`.
  The newly found topology experiment is in `docs/release-0560.md`.
