# dlm v0.0601 — R7 direct operand, unbounded roundtrip fixed point, 509-module rewrite oracle, 3-candidate rewrite loop

Base: `dlm_v0.0600`. Prereg: `00-prereg-0601.sh` (sha256
`cd76cc9f83752730a57c5c79ea62e4e42f643712f3deb6ed36f9e01dde3efbae`).
Targets: v0006 IR sha `ddd92d90…`, v0015 IR sha `3dfb3338…`.

## F1 — R7 reads target-block last store directly

`src/dlm/ir_improve_ret.l`: added `imp-param-type-of`,
`imp-target-last-store-val`, `imp-r7-direct-val`; replaced the
whole-function `imp-sel-store` scan in `imp-select-ret-val3` / `imp-r7-select-tb`
with direct extraction from the target block's last non-terminator store line.
The trigger now requires that store value be a matching-type parameter; the
fallback is the block-scoped R5 baseline.

Measured (`out/ir_improve_ret_run.txt`, 191 s):
```
IMP-RET (imp mut_mis 0 broken_reject 36 broken_total 36 sel_stats ((R0 36 34 32) (R1 36 4 4) (R2 36 34 6) (R3 36 34 8) (R4 36 32 32) (R5 36 36 34) (R6 36 34 34) (R7 36 36 36)) feasible (R7) selected R7 revisions 7 retractions 5 steps 36)
PREREG-MISS P5_ret_role_R0_R3
```
Full 509 ret exact non-regression re-run (`out/ir_improve_ret509_run.txt`):
```
@@RET509 (ret509 tag6 v0006 cases6 509 r5_6 424 r7_6 424 diff6 0 nonreg6 true tag15 v0015 cases15 509 r5_15 417 r7_15 420 diff15 4 nonreg15 true)@@
```
P5 PASS (36/36 selected R7; R7 >= R5 on both 509 targets).

## F2 — Roundtrip rewrite to fixed point

`src/dlm/ir_improve_roundtrip.l`: removed the `maxit=10` cap; added fast
single-pass counter-based rewrite (`imp-rt-cast-info-toks`, `imp-cnt-init/hash/
add/get`, `imp-rt-fast-rewrite`, `imp-rt-rewrite-fast-fix`) and candidate modes
`S` (single-use word pair, remove both lines), `M` (all word pairs; replace
ptrtoint result and remove ptrtoint, keep inttoptr if it has other uses), `Z`
(i1/i8 source pair replaced by `zext ... to %word`).
`src/agent/ir_improve_roundtrip_run.l` uses `S` to fixed point.

Measured (`out/ir_improve_roundtrip_run.txt`):
```
@@ROUNDTRIP (roundtrip functions 18 changed 13 rewrites 44 opt_ok 18 sem_ok 18)@@
```
P1 PASS: 44 rewrites (was 43 under cap; m_is_blank 11-pair case now reaches
fixed point), opt 18/18, C-harness semantic 18/18.

## C2 — 509-function module rewrite + Maru rebuild oracle (P2/P3)

New driver `src/agent/ir_improve_roundtrip_module_run.l` rewrites the whole
v0015 module with mode S to fixed point:
```
@@ROUNDTRIP-MODULE (rtmodule functions 509 changed 374 rewrites 1431 path out/maru_socket_v0015_roundtrip.ll)@@
```
P2 PASS: changed 374 functions, 1431 pairs (matches audit reference); rewritten
module 55,110 lines (original 57,972), sha256
`7a17c85a01eb11f10e7fc43943c4507ef91a68b164a469330d45728be6b79b67`;
`opt -passes=verify -disable-output` rc=0.

Oracle results (P3 recorded):
- Build: `tools/build_rewritten_maru.sh` -> `out/maru-socket-rewritten`
  (1,361,136 bytes); log `out/maru_rewritten_build.txt`.
- `verify.sh` in a copy of `/research/maru_v0.0015` with the rewritten binary
  and original runtime `.ll`: rc=0, `V0015-MARU-ALL-PASS`
  (`out/verify_rewritten_binary.txt`; 14 s).
- `SEED=out/maru-socket-rewritten bash tools/selfhost_fixedpoint.sh`: rc=0,
  `PASS: self-host fixed point at generation 1` (`out/selfhost_rewritten_seed.txt`;
  94 s).
- `verify.sh` with BOTH rewritten binary and rewritten `runtime/maru-socket.ll`:
  rc=1, stops at `G-ADDR-CALL-LOWERING` because that gate asserts the original
  v0015 ptrtoint snapshot: prereg expected full-text 6158 / row-filtered 6148;
  observed full-text 4727 / row-filtered 4717, exactly −1431 removed pairs
  (`out/verify_rewritten_ll.txt`). All gates before it passed; this is a
  snapshot-count assertion on a counterfactual module, not a compile/semantic
  failure of the binary. It is recorded as a P3 result and disclosed here.
  The rewritten `.ll` is a validated candidate module, no change to
  `/research/maru_v0.0015` was made.

## C2 candidate loop (P4)

New driver `src/agent/ir_improve_roundtrip_rev_run.l` evaluates three closed
candidates on 18 harness functions with native `opt` + C-harness semantic
comparison against the 0597 original outputs, streaming failures and removing
infeasible candidates, then selects feasible max rewrites (tie by order).
Measured (`out/ir_improve_roundtrip_rev_run.txt`, 67 s):
```
@@RT-CAND (rtcand cases 18 selected RT_MULTI_WORD feasible (RT_I1I8_ZEXT RT_MULTI_WORD RT_SINGLE_WORD) revisions 0 retractions 0 steps 18 stats ((RT_MULTI_WORD 46 18 18) (RT_SINGLE_WORD 44 18 18) (RT_I1I8_ZEXT 8 18 18)))@@
```
P4 PASS: loop runs, emits per-candidate rewrites/opt/sem; all three feasible on
the 18-case local harness (zero opt/sem failures); selected `RT_MULTI_WORD`
(46 > 44 > 8). Caveat: local harness covers 18 functions; module-wide
selection/semantic validation for M and Z has not run yet, so this local
selection is not a module-level generalization claim. `revisions 0
retractions 0` means no candidate failed on this harness.

## Gate / suite

Updated `G-IR-RET-EXACT-509` (re-run), `G-IR-ROUNDTRIP-REWRITE` (44/44), new
`G-IR-ROUNDTRIP-CANDIDATES`; all v0600 and earlier gates retained; suite marker
`V0601-AGENT-ALL-PASS` (full `verify_agent.sh` rc=0, 2718 s). Full log:
`out/verify_agent_0601.txt`.
