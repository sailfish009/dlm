# DLM v0.0600 — ret-role order/R7 trigger/P5 fixes, full-509 ret exact gate, C2 roundtrip classification + closed rewrite operator

Base: `dlm_v0.0599`. Pre-registration: `00-prereg-0600.sh` / `.sha256`
(sha256 `60ee1388dad94ff5453577f522dc2d1e6b24ffadf8931b931e985b608c858dd9`).

## C3 fixes

- `src/dlm/ir_improve_ret.l`: `imp-store-vals-rev` now returns
  `(irn-rev out ())` so the list is newest-first as preregistered.
- `src/agent/ir_improve_ret_run.l:130`: P5 condition fixed from `or` to
  `(and p5 (>= best 36))`.
- `src/dlm/ir_improve_ret.l`: R7 trigger narrowed to the target block's last
  non-terminator instruction being a `store` (with a parameter store operand),
  otherwise falling back to the R5 block-scoped baseline.
- Corrected `docs/release-0599.md` direction in both 0599 and 0600 trees:
  `ptrtoint` consuming an `inttoptr` result (inttoptr -> ptrtoint).

### 36 harness ret cases (`out/ir_improve_ret_run.txt`, 190 s)

```
IMP-RET (imp mut_mis 0 broken_reject 36 broken_total 36 sel_stats
 ((R0 36 34 32) (R1 36 4 4) (R2 36 34 6) (R3 36 34 8)
  (R4 36 32 32) (R5 36 36 34) (R6 36 34 34) (R7 36 36 36))
 feasible (R7) selected R7 revisions 7 retractions 5 steps 36)
PREREG-MISS P5_ret_role_R0_R3
```
- R7 now reaches 36/36 and is the sole feasible selector; R5 baseline 34/36.
- P5 prereg miss remains recorded (R1/R2 do not produce 36/36 semantic/opt).

### Full 509 ret exact (`out/ir_improve_ret509_run.txt`, 388 s)

```
@@RET509 (ret509 tag6 v0006 cases6 509 r5_6 424 r7_6 424 diff6 0 nonreg6 true
 tag15 v0015 cases15 509 r5_15 417 r7_15 420 diff15 4 nonreg15 true)@@
```
- v0006: R5 424/509, R7 424/509, diff 0.
- v0015: R5 417/509, R7 420/509 (+3), diff 4; R7 >= R5 on both.
- Old R7 overfit (oldest-first order + unconditional param store override,
  regressing to 213/212) is closed; narrowed trigger gives non-regression plus
  3 improvements on v0015.
- Gate timeout 500 s (driver 388 s).

## C2 roundtrip classification + closed rewrite operator

`src/dlm/ir_improve.l` / `src/agent/ir_improve_scan_run.l` now classify the
3,980 immediate `inttoptr -> ptrtoint` chains:
```
rt_word_const 3614 rt_word_reg 118 rt_i1 233 rt_i8 15 rt_other 0
```
(total 3980; matches independent audit 3614/118/233/15).

Closed rewrite operator `src/dlm/ir_improve_roundtrip.l` + driver
`src/agent/ir_improve_roundtrip_run.l`:
- detect immediate `%a = inttoptr %word <val> to %oop` followed by
  `%b = ptrtoint %oop %a to %word` with source constant/register, `%a` used
  only by the pair;
- replace all `%b` token uses with the `%word` source token, remove both cast
  lines; iterate to fixed point (max 10).
- validation over 18 harness functions with native opt + C harness vs 0597
  orig outputs (`out/ir_improve_roundtrip_run.txt`, 58 s):
```
@@ROUNDTRIP (roundtrip functions 18 changed 13 rewrites 43 opt_ok 18 sem_ok 18)@@
```
- Caveat: module-wide rewrite + `/research/maru_v0.0015/verify.sh` +
  `selfhost_fixedpoint.sh` oracle rebuild is still a follow-up; this version
  gates per-function opt + 18 C-harness semantic preservation.

## Gates

- updated `G-IR-IMPROVE-SCAN` (category fields)
- updated `G-IR-RET-ROLE-OPERATOR` (newest-first stats; P5 miss retained)
- new `G-IR-RET-EXACT-509 PASS` (509x2 exact non-regression)
- new `G-IR-ROUNDTRIP-REWRITE PASS` (18 harness, 13 changed, 43 rewrites,
  opt 18/18, semantic 18/18)
- all v0599 and earlier gates retained; suite marker
  `V0600-AGENT-ALL-PASS`.

## Full verification
`bash verify_agent.sh` completed with all v0599 and earlier gates plus
`G-IR-RET-EXACT-509 PASS` and `G-IR-ROUNDTRIP-REWRITE PASS`; final marker
`V0600-AGENT-ALL-PASS`. Log: `out/verify_agent_0600.txt`.
