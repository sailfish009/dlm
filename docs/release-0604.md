# dlm v0.0604 — G1 adaptive GC adoption record + validation gates + P3 miss

Base: `dlm_v0.0603`. Validation prereg: `00-prereg-0604.sh` (sha256
`81f9f5626d5a12c6737e4f7b5b115558a0766856d2a51d36484aa3746648fc03`). Underlying experiment prereg is
`/research/maru_v0.0017/00-prereg-0017.sh` (fixed before build).

## Candidate G1 result (maru_v0.0017)

- Source: `gc.l` post-sweep threshold `max(131072, 2*objects-live)` with
  threshold==1 stress guard; STORE-OOP moved outside memory-block guard.
- Validation gates (`out/maru0017_audit.txt`, `out/g1_check.txt`,
  `out/profile_g1_recomputed.txt`):
  - `G-MARU0017-ALIAS-GUARD PASS`: runtime+image0 lines 54377, ptrtoint rows
    2530, word_const 0, roundtrip total 356, bitcast 17; STORE-OOP outside
    guard True; GC adaptive source True.
  - `G-MARU0017-SELFHOST PASS`: V0017-ALL-SUITES-PASS, gen2 fixed point,
    image0 == runtime `.ll` sha256 `938120e6…`.
  - `G-MARU0017-GC-ADAPTIVE PASS-WITH-MISS`:
    - module-M: 251.744 s -> 110.714 s (2.27×), GC 7325 -> 1445, RSS
      46,140 -> 81,332 KB; all within prereg P2/P3/P4 bounds.
    - cfgfix: GC 249 -> 100, RSS 20,716 -> 34,468 KB, wall 4.639 -> 4.829 s
      best (5.247/4.905/4.829 runs) — **PREREG-MISS P3_cfgfix_wall_le_3.8**
      retained and disclosed; small-workload regression caused by larger
      retained heap/free span.
  - `G-MARU0017-PROFILE PASS`: module-M samples 245,656 -> 114,149; GC
    share 77.11% -> 52.74%; mark-and-trace 136,025 -> 25,336 (81.4% less);
    allocate 53,401 -> 22,671; collect 12,167 (10.66%).
- Adoption status: feasible on correctness and large-scale performance,
  accepted with documented small-workload regression and RSS tradeoff.
  Next closed candidates (not implemented here): G1 factor k=1 or cap/min
  threshold to limit retained span, G2 free-list separation, G3 mark filter
  inlining, then eval call-frame/context pooling (now eval core+frames rose
  to 34.10% after GC fell). Dead literal inttoptr cleanup (audit observation)
  remains a separate emitter candidate.

## DLM verification

New gates `G-MARU0017-ALIAS-GUARD`, `G-MARU0017-SELFHOST`,
`G-MARU0017-GC-ADAPTIVE`, `G-MARU0017-PROFILE`; all v0603 gates retained.
Full `verify_agent.sh` was run with `MARU_ROOT=/research/maru_v0.0017` to
validate DLM on the candidate runtime; log `out/verify_agent_0604.txt`:
rc=0, **2342 s**, `V0604-AGENT-ALL-PASS`. v0603's default v0006 run was
3199 s, so this is a 1.37× shorter DLM verification wall on the candidate
(not apples-to-apples because the baseline runtime differs; the clean
controlled wall comparison is module-M v0016-vs-v0017 above, 2.27×).
Caveat on IR counts: 356 is `to %word` roundtrips; including 3 same-width
i8→%oop→i8 verbatim roundtrips gives 359 total (word_reg 111, i1 233,
i8 15), word_const remains 0.
