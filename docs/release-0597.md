# DLM v0.0597 — tokenizer/flag/pointer-spec correction, T0-T10 remeasurement, CFG dominance rule D

Base: `dlm_v0.0596`. Pre-registration: `00-prereg-0597.sh` / `.sha256`
(sha256 `2bef14a1cb8dfc607c3d5494f14445c66f2a2a2b111aebfa25ba8291448fcdc7`).

## Audit findings confirmed and fixed

1. **Quoted pointer-type tokenization** (`tools/run_native_ir_repair_bench.py`):
   `TOKEN_RE` now includes `%"[^"]+"\**` as a single token before the string
   pattern. `%"<target-function>"*` no longer splits into `%"..."` + `*` with
   `%` lost. This restores `%r40` in v0015 `m_long->string/emit.code` as a
   pointer-typed candidate.
2. **Arithmetic flag parsing** (`native_like_def_entry` in
   `tools/run_ir_undef_theory_rev.py` and `irn-op-ty` in `src/dlm/ir_native.l`):
   `nsw`/`nuw`/`exact` are skipped before the type token (e.g. `sub nsw %word ...`).
3. **Unified pointer predicate**: Python `pointerish` and Maru `irn-ptr-type?`
   now both accept exactly `ptr`, `%oop`, or a type ending in `*`.
4. **CFG dominance**: `cfg_dominators` computes reachable dominator sets from
   the block graph; candidate rule `D` is a hard filter preferring dominating
   candidates when any exist, with fallback to the eligible pool. Native
   `irur-select` mirrors this with a fifth `dom` field per candidate.
   - An initial implementation bug in the dominator fixed-point (`new = {b}`
     intersected with predecessor dominators) produced empty dom sets; it was
     found while tracing the first D run and fixed to
     `new = set(reach); intersect preds; new.add(b)`. The pre-fix log is kept
     at `out/ir_undef_rev_bench_dbug.txt`; final numbers below use the fixed
     implementation.

## Candidate theories (11)

`T0 ()`, `T1 (A)`, `T2 (R)`, `T3 (R A)`, `T4 (A R)`, `T5 (K)`,
`T6 (R K)`, `T7 (R E K)`, plus D-augmented:
`T8 (R K D)`, `T9 (R A D)`, `T10 (R E K D)`.

## Measured results (`out/ir_undef_rev_bench.txt`, 67 s)

```
IRUR-WORKER v0006 applicable=414 mut_reject=414 sem_cases=46
IRUR-WORKER v0015 applicable=414 mut_reject=414 sem_cases=46
IRUR-EQUIV cases=828 checks=9108 mismatch=0
IRUR-BASE feasible=11 selected=T0 underdet=true
IRUR-FINAL selected=T6 feasible=4 revisions=7 retractions=3 steps=18
           underdet=true sem_v0006=46/46 sem_v0015=44/46
           accept_v0006=414/414 accept_v0015=414/414
           exact_v0006=296 exact_v0015=290
IRUR-DOM dom_false_defs=222 dom_cases=15 div_t6_t8=0 div_t7_t10=0 div_t3_t9=0
```

Per-theory (compiler accept/exact; semantic pass/46):

| theory | rules | v0006 accept | v0006 exact | v0006 sem | v0015 accept | v0015 exact | v0015 sem |
|---|---|---|---|---|---|---|---|
| T0 | - | 414/414 | 72 | 39/46 | 414/414 | 58 | 38/46 |
| T1 | A | 414/414 | 264 | 44/46 | 414/414 | 255 | 41/46 |
| T2 | R | 414/414 | 261 | 39/46 | 414/414 | 248 | 38/46 |
| T3 | R,A | 414/414 | 299 | 46/46 | 414/414 | 290 | 43/46 |
| T4 | A,R | 414/414 | 299 | 46/46 | 414/414 | 290 | 43/46 |
| T5 | K | 414/414 | 262 | 44/46 | 414/414 | 256 | 42/46 |
| T6 | R,K | 414/414 | 296 | 46/46 | 414/414 | 290 | 44/46 |
| T7 | R,E,K | 414/414 | 295 | 46/46 | 414/414 | 289 | 44/46 |
| T8 | R,K,D | 414/414 | 296 | 46/46 | 414/414 | 290 | 44/46 |
| T9 | R,A,D | 414/414 | 299 | 46/46 | 414/414 | 290 | 43/46 |
| T10 | R,E,K,D | 414/414 | 295 | 46/46 | 414/414 | 289 | 44/46 |

Observed conclusions:
- All 11 theories now pass compiler repair accept 414/414 on both targets;
  `m_long->string/emit.code` no longer fails dominance for T1/T3/T4/T5/T6.
  The 0596 P1 and P4 misses were consequences of the tokenizer/flag bug.
- Semantic stream reduces feasible 11 -> 4 ({T6,T7,T8,T10}); revisions=7,
  retractions=3. MDL selects 2-rule T6 (R,K).
- T6 and T7 both reach semantic v0006 46/46 and v0015 44/46 (remaining v0015
  failures are the two ret findings outside undef scope). T6 has higher exact
  on both targets in this measurement (296 vs 295, 290 vs 289) and fewer rules.
- CFG dominance D: 222 non-dominating candidate defs occur in 15/828 cases,
  but after the tokenizer fix D changes no selected candidate for the tested
  pairs (divergence 0 for T6/T8, T7/T10, T3/T9). D is therefore a defensive
  structural filter with no observed effect on this benchmark set; it does not
  improve or degrade compiler accept, exact, or semantic counts here.
- Native Maru Lisp selection equals Python oracle model on 828 cases x 11
  theories = 9108 checks, mismatch 0.

## Predictions

All 0597 preregistered predictions P1-P5 passed; no PREREG-MISS emitted.

## Gates

- `G-IR-UNDEF-THEORY-EQUIV PASS` (9108 checks, mismatch 0)
- `G-IR-UNDEF-REVISION PASS` (base feasible 11, final feasible 4, selected T6,
  revisions 7, retractions 3, sem 46/44, accept 414/414, exact 296/290)
- `G-IR-UNDEF-DOMINANCE PASS` (D preserves accept/semantics; divergence 0)
- all v0596 and earlier gates retained; suite marker `V0597-AGENT-ALL-PASS`.

## Caveats

- Oracle verdict collection remains Python + opt + clang/C harness; revision,
  admission/retraction, selection, and native theory selection are Maru Lisp.
- Native selection equivalence uses the 828 feature-summary cases x 11 theories;
  full-line native repair equivalence for all 414 compiler cases is still not
  end-to-end gated.
- Semantic non-undef baseline is the existing native semantic benchmark's 37
  theory-independent cases per target; only the 9 undef cases/target constrain
  undef theories.
- D's zero divergence is relative to the measured 828 cases and the current
  token-feature model; it does not prove CFG dominance is unnecessary for
  arbitrary IR.

## Full verification
`bash verify_agent.sh` completed with all v0596 and earlier gates plus
`G-IR-UNDEF-THEORY-EQUIV`, `G-IR-UNDEF-REVISION`, `G-IR-UNDEF-DOMINANCE`;
final marker `V0597-AGENT-ALL-PASS`. Log: `out/verify_agent_0597.txt`.
