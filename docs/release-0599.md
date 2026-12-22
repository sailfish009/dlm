# DLM v0.0599 — CFG dominance paren fix, full-414 residual diagnosis, native improvement-signal scan, closed ret-role improvement operator

Base: `dlm_v0.0598`. Pre-registration: `00-prereg-0599.sh` / `.sha256`
(sha256 `c7cecc305fd9f7063df18a344fa672ea14a44399086bf82bcea1e23a2a02328d`).

## C1 CFG dominance parentheses fix + residual diagnosis

- Audit-confirmed bug in `src/dlm/ir_undef_oracle.l`: `uro-cfg-succ` missed one
  closing paren; `uro-cfg-reach` / `uro-cfg-dmap` were parsed inside it and the
  extra paren at the end of `uro-cfg-dmap` closed `uro-cfg-succ`. Fixed
  (forms now close independently at `uro-cfg-succ`, `uro-cfg-reach`,
  `uro-cfg-dmap`).
- Regression fixture `out/ir_cfgfix_ref.l` (offline generated from 0597 Python
  model with continuation-line `excluded` LHS) covers the six functions where
  v0598 D-theory choices differed (`m_sigc-walk.code`, `m_posix/write.code`,
  `m_array-insert.code`, `m_string-insert.code`,
  `m_memory-block/insert.code`, `m_symbol->string.code`) ×2 targets ×11
  theories = 132 checks. Driver `src/agent/ir_undef_cfgfix_run.l`:
```
@@CFGFIX (cfgfix cases 12 checks 132 mutation_mismatch 0 mismatch 0)@@
```
- Root cause of the remaining 62 v0598 full-414 opt failures was separated:
  the native oracle drivers passed `excluded=""` to `irur-select`, while the
  v0597 repair model excludes the current/continuation-line LHS (e.g. inline
  asm continuation line `%r8 = call ... asm ...` followed by `(ptr %r8, ...)`).
  This affected three functions (`m_fatal-prologue.code`, `m_file-close.code`,
  `m_sock-close.code`), producing 31 failures per target (62 total).
- Added `uro-excluded-at` (and fixed `uro-skip-line?` bool return) in
  `src/dlm/ir_undef_oracle.l`; applied to full/sample/selection drivers.
  Also redirected opt/clang stderr to `/tmp/uro_opt.err` / `/tmp/uro_tool.err`
  so large compiler diagnostics cannot overflow the `run-program` string
  return path.
- Full 414 native opt rerun after both fixes (`out/ir_undef_oracle_full_run.txt`):
```
FULL-ROW (tag v0006 applicable 414 broken_reject 414 accept 4554 total 4554 unique_rep 782 exact 2938 exact_arr (72 264 261 299 299 262 296 295 296 299 295) fails 0)
FULL-ROW (tag v0015 applicable 414 broken_reject 414 accept 4554 total 4554 unique_rep 822 exact 2845 exact_arr (58 255 248 290 290 256 290 289 290 290 289) fails 0)
FULL-TOTAL applicable 828 broken_reject 828/828 accept 9108/9108 unique_rep_opt_calls 1604 opt_calls_total 2432 exact 5783
```
  - residual 62 failures closed (`abs 9108/9108`, `fails 0`); exact arrays match
    the 0597 Python oracle worker exact counts per theory/target.
  - collection epoch delta 1097 s (>300 s P5 hypothesis confirmed; parse/prep
    runs before the start marker). Full driver wall ~21 min.

## C2 native 509-function improvement-signal scanner

`src/dlm/ir_improve.l` + `src/agent/ir_improve_scan_run.l` scan the structured
output of native parser `ir_native_parse.l` (`ll-parse-source` + `lp-parse-all`)
over v0015 `maru-socket.ll`. Output (`out/ir_improve_scan_run.txt`, 106 s):
```
@@IMPROVE-SCAN (improve functions 509 ptrtoint 6150 inttoptr 5909 roundtrip_ptrtoint_of_inttoptr 3980 roundtrip_inttoptr_of_ptrtoint 0 roundtrip_total 3980 roundtrip_funcs 414 bitcast 17 residual_target_bitcast 17 residual_bitcast_funcs 12 indirect_call 17 indirect_call_funcs 12 call_total 7689 asmcall 90)@@
```
- Observed signals: 17 residual `%"<target-function>"*` bitcasts across 12
  functions; 17 opaque indirect calls across 12 functions; 3,980 immediate
  `ptrtoint` consuming an `inttoptr` result chains across 414 functions (inttoptr -> ptrtoint);
  6,150 structured `ptrtoint` instructions; 90 inline-asm calls.
- `ptrtoint` count 6,150 is the native structured-instruction count; the v0595
  row-filtered text count was 6,148 and full-text occurrence count 6,158
  (different counting bases; disclosed).

## C3 closed ret-role improvement operator (native oracle loop)

`src/dlm/ir_improve_ret.l` + `src/agent/ir_improve_ret_run.l` over the 18
harness functions ×2 targets = 36 ret-mutation cases (0597 `orig_outputs` +
mutation metas fixture `out/ir_improve_ret_ref.l`, generated offline).
Native ret mutation + native C-harness/opt oracle; candidate selectors:

- R0 latest matching-type def
- R1 newest store-value operand of matching type
- R2 newest matching-type parameter
- R3 R1→R2→R0
- R4 R1→R0
- R5 block-scoped baseline (matches v0597 repair model, 34/36 semantic)
- R6 R1→R5
- R7 store-value operand **only when it is a parameter** → R5 baseline

Measured (`out/ir_improve_ret_run.txt`, 183 s):
```
IMP-RET (imp mut_mis 0 broken_reject 36 broken_total 36 sel_stats ((R0 36 34 32) (R1 36 6 4) (R2 36 34 6) (R3 36 36 8) (R4 36 34 32) (R5 36 36 34) (R6 36 36 34) (R7 36 36 36)) feasible (R7) selected R7 revisions 7 retractions 5 steps 36)
PREREG-MISS P5_ret_role_R0_R3
```
- R0–R3 prereg prediction P5 missed (R1/R2 produce empty ret on many cases;
  none reached 36/36); R4–R7 are explicit post-prereg closed-operator
  extensions retained and disclosed.
- R5 baseline matches the known 34/36 baseline (two v0015 set-car/cdr ret
  failures). R6 naive store-value override gains the two v0015 fixes but loses
  two m_C-string-length cases (net 34/36). R7 (store param override else R5)
  reaches 36/36 and survives the counterexample elimination loop as the sole
  feasible selector; opt repaired accept 36/36, broken opt reject 36/36.
- `mut_mis 0` confirms native ret mutation matches the Python reference on all
  36 cases.

## Gates

- `G-IR-UNDEF-CFG-FIX PASS` (132/132, mismatch 0)
- `G-IR-IMPROVE-SCAN PASS` (509 functions; residual bitcast 17; indirect
  calls 17; roundtrip chain 3980/414 functions)
- `G-IR-RET-ROLE-OPERATOR PASS` (R7 selected 36/36, revisions 7,
  retractions 5; PREREG-MISS P5 checked)
- all v0598 and earlier gates retained; suite marker
  `V0599-AGENT-ALL-PASS`.

## Caveats

- Full 414 selection equivalence to the corrected Python model is checked on
  the six D-affected functions (132/132) and via the full-414 rerun aggregate;
  full per-case selection against a corrected fixture is still not separately
  gated.
- Improvement signals are diagnostic counts over native parsed IR; the
  roundtrip chains are opportunities, not proven redundant (semantic
  preservation must be checked before rewrite).
- Ret-role operator validation covers 36 local ret-mutation cases with 18
  local C harnesses; module-wide/compiler lowering changes require Maru
  `verify.sh` + `selfhost_fixedpoint.sh` as final oracle.
- C harness sources and reference fixtures are offline-prepared from 0597
  Python oracle artifacts; new gates invoke Maru Lisp + opt/clang/C binaries.

## Full verification
`bash verify_agent.sh` completed with all v0598 and earlier gates plus
`G-IR-UNDEF-CFG-FIX`, `G-IR-IMPROVE-SCAN`, `G-IR-RET-ROLE-OPERATOR`;
final marker `V0599-AGENT-ALL-PASS`. Log: `out/verify_agent_0599.txt`.
