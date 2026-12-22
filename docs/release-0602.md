# dlm v0.0602 — fast M dead-inttoptr fix, linear token map, negative-control retraction, module M/Z rewrite + Maru oracle

Base: `dlm_v0.0601`. Prereg: `00-prereg-0602.sh` (sha256
`5b72a1322fcfd9936d4e9ddc266b9b02bd7f8ab34727895f47bd565bb0fb6a2c`).
Targets: v0006 sha `ddd92d90…`, v0015 sha `3dfb3338…`.

## F1 — fast/slow M equivalence, dead inttoptr, Z same-width i8

Audit finding: slow M removed ptrtoint uses one at a time, so after the last
use it removes the now-dead inttoptr; fast M decided removal from the
pre-pass `cntA == 2` only, leaving 1,028 dead inttoptr lines in the 509
module. Fix in `src/dlm/ir_improve_roundtrip.l`:
- `imp-rt-fast-pair` aggregates per-`%a` consumed ptrtoint counts (`imp-rc-inc/
  get`); after the pointer scan, an inttoptr line is removed when
  `removedA > 0 and cntA - removedA == 1`.
- Mode M/S unchanged in pair semantics; mode `D` (RT_UNSAFE_DROP) removes the
  ptrtoint without substituting its result; mode `N` (RT_UNSAFE_I1I8)
  substitutes an i1/i8 source directly into `%word` uses without `zext`.
- Mode Z now also handles same-width i8→%oop→i8 pairs (`dstty == srcty`) by
  direct substitution, covering the 3 pairs audit found in `m_copy-bytes` /
  `m_platform/move-bytes`; total Z pairs 248 (3,732 + 248 = 3,980/3,980).

Fast/slow equivalence driver `src/agent/ir_improve_roundtrip_modes_run.l`
(18 harness functions × modes S/M/Z; `out/ir_improve_roundtrip_modes_run.txt`):
```
@@RTEQ (rteq functions 18 modes 3 lines_mismatch 0 pairs_mismatch 0 deadM 2 dead0 2 deadM_resid 0 s_pairs 44 m_pairs 46 z_pairs 8)@@
@@PREREG-MISS (p1_deadm_0 expected 0 observed 2 preexisting 2 residual 0)@@
```
P1: final lines and pair counts match slow/fast for all three modes; dead
inttoptr after fast M equals the original pre-existing dead count (2 on the
harness), residual 0. **PREREG-MISS P1_deadM_0** retained: prereg predicted
absolute deadM 0, actual absolute contains 2 pre-existing dead inttoptrs in
the original harness (module absolute 299).

## F2 — linear token substitution

`imp-rt-map-*` + `imp-rt-replace-line-map` build a token→replacement hash map
once per pass and do one tokenization/lookup per output line instead of
re-tokenizing per substitution. Native M-only 509-module timing:
`out/ir_improve_roundtrip_module_m_timing.txt`, 254 s (prereg target <300 s;
old fast substitution path exceeded 180 s and was not linear). M output
deterministic: sha256 `2466294534eb21e97adef6a6642aa49b366c16ffbf39627c058c50a95aabdebb`.

## Candidate loop with negative controls

`src/agent/ir_improve_roundtrip_rev_run.l` candidate space expanded to 5:
`RT_UNSAFE_DROP` (D), `RT_UNSAFE_I1I8` (N), `RT_SINGLE_WORD` (S),
`RT_MULTI_WORD` (M), `RT_I1I8_ZEXT` (Z). 18 harness functions, native opt +
C-harness semantic against 0597 originals (`out/ir_improve_roundtrip_rev_run.txt`):
```
@@RT-CAND (rtcand cases 18 selected RT_MULTI_WORD feasible (RT_I1I8_ZEXT RT_MULTI_WORD RT_SINGLE_WORD) revisions 2 retractions 1 steps 18 stats ((RT_MULTI_WORD 46 18 18) (RT_UNSAFE_I1I8 8 15 15) (RT_UNSAFE_DROP 46 4 4) (RT_SINGLE_WORD 44 18 18) (RT_I1I8_ZEXT 8 18 18)))@@
```
P3: retraction path actually executed — 2 negative candidates eliminated
(revisions 2), 1 selected candidate retracted (retractions 1); valid S/M/Z
survive; selected M (46 max rewrites). Local harness only; module-level
candidate validation is below.

## 509-function module M/Z rewrite (P4)

`src/agent/ir_improve_roundtrip_module_mz_run.l` (both modes in one run,
454 s; `out/ir_improve_roundtrip_module_mz_run.txt`):
```
@@ROUNDTRIP-MODULE-M (rtmodule mode M functions 509 changed 414 rewrites 3732 dead0 299 dead1 299 dead_resid 0 path out/maru_socket_v0015_roundtrip_m.ll)@@
@@ROUNDTRIP-MODULE-Z (rtmodule mode Z functions 509 changed 138 rewrites 248 dead0 299 dead1 299 dead_resid 0 path out/maru_socket_v0015_roundtrip_z.ll)@@
@@PREREG-MISS (p4_deadm_0 expected 0 observed 299 preexisting 299 residual 0)@@
```
- M: 414 changed, 3,732 pairs, 51,781 lines (old 0601 M audit 52,809 −
  1,028 = 51,781), sha256 `2466294534…`; opt verify rc=0.
- Z: 138 changed, 248 pairs (incl. 3 same-width i8), 57,956 lines, sha256
  `41fda9d7…`; opt verify rc=0.
- Original v0015 has 299 pre-existing dead inttoptrs (not introduced by M/Z);
  dead residual after both modes is 0. **PREREG-MISS P4_deadM_0** retained
  (predicted absolute 0, observed 299 pre-existing).
- Independent Python scan confirms dead 299 (M/Z), ptrtoint 2420/5904,
  inttoptr 3453/5899 on M/Z outputs.

## Module oracle (P5)

Both rewritten modules built with `tools/build_rewritten_maru.sh`:
- M: `out/maru-socket-rewritten-m` (1,361,136 bytes; `out/maru_rewritten_m_build.txt`);
  verify.sh on copy with rewritten binary + original v0015 `.ll`:
  rc=0 `V0015-MARU-ALL-PASS` (`out/verify_rewritten_m_binary.txt`);
  `selfhost_fixedpoint.sh` with rewritten seed: rc=0
  `PASS: self-host fixed point at generation 1`
  (`out/selfhost_rewritten_m_seed.txt`).
- Z: `out/maru-socket-rewritten-z` (same size; `out/maru_rewritten_z_build.txt`);
  verify.sh rc=0 `V0015-MARU-ALL-PASS`
  (`out/verify_rewritten_z_binary.txt`); selfhost_fixedpoint rc=0 generation 1
  (`out/selfhost_rewritten_z_seed.txt`).
- Module-level feasibility: S (0601 oracle), M and Z all feasible on the
  binary+original-ll verify and selfhost oracle; rewrite counts are S 1,431,
  M 3,732, Z 248, so max-rewrite selection is M among oracle-feasible
  candidates. No module-level retraction occurred because M and Z both
  passed; negative-control retraction is demonstrated at harness level in P3.
  `/research/maru_v0.0015` unchanged (sha `3dfb3338…`).
  Note: verify.sh on the rewritten `.ll` itself still stops at the legacy
  `G-ADDR-CALL-LOWERING` ptrtoint snapshot gate (as in 0601); binary +
  original `.ll` is the oracle used here and was explicit in prereg P5.

## Gates / suite

New `G-IR-ROUNDTRIP-FAST-SLOW`, `G-IR-ROUNDTRIP-MODULE-MZ`; updated
`G-IR-ROUNDTRIP-REWRITE` (44/44), `G-IR-ROUNDTRIP-CANDIDATES` (5 candidates,
revisions 2 retractions 1); all prior gates retained. Full
`verify_agent.sh`: rc=0, 3182 s, marker `V0602-AGENT-ALL-PASS`
(`out/verify_agent_0602.txt`).
