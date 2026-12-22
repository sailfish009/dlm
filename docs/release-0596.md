# DLM v0.0596 — counterexample adoption/retraction loop for LLVM-IR undef-repair constraint theories

Base: `dlm_v0.0595`. Pre-registration: `00-prereg-0596.sh` / `.sha256`
(sha256 `671538f82fd2a66e2e35fe65afd7043f91ccc03a010b4d56abddd6300fa4c8d3`).
Note: the proposed label `dlm_v0.0592` was already occupied in this lineage;
the experiment is instantiated as successor `dlm_v0.0596`.

## Experiment

The `axiom_rev.l` negative/positive constraint revision pattern is connected
to the IR domain: candidate theories are ordered constraint keys for choosing
a replacement SSA value for an undefined pointer operand in native undef repair.

Rules on a candidate definition `(name, type, op, literal-inttoptr-flag)`:
- `R`: candidate is not used as a store value
- `A`: candidate op is not `inttoptr`
- `K`: candidate is not `inttoptr` of an integer literal (computed inttoptr allowed)
- `E`: candidate universe expands to address-producing ops `{alloca, getelementptr, bitcast, phi}`
  and `E` acts as a priority key when listed

Candidate theories (ordered priority keys; higher lexicographic key bit wins, ties newest def):
`T0 ()`, `T1 (A)`, `T2 (R)`, `T3 (R A)`, `T4 (A R)`, `T5 (K)`,
`T6 (R K)`, `T7 (R E K)`.

Oracle harness (Python + `opt` + `clang`/C execution) produces verdicts for
two pinned targets (`v0006`, `v0015`):
- compiler oracle: 414 applicable undef-mutated functions per target
  (`opt -passes=verify` isolated; broken reject 414/414; repaired accept + exact)
- semantic oracle: existing 18-function / 46-case C differential harness per
  target (`phi 9, br 10, undef 9, ret 18`; theory affects only the 9 undef cases)
  using native baseline rows for the 37 theory-independent non-undef cases.

The admission/retraction/selection loop is native Maru Lisp
(`src/dlm/ir_undef_rev.l`, driver `src/agent/ir_undef_rev_run.l`):
- base feasible theories = compiler hard constraint (accept = applicable = 414
  on both targets)
- deterministic stream of the 18 theory-dependent semantic cases (v0006 then v0015)
- a failing observed case eliminates failing theories; `revisions` counts newly
  eliminated theories, `retractions` counts elimination of the selected theory
- selection rule: minimum rule count (MDL), then max sum compiler exact, then
  lexicographic theory id.

Native theory selection implementation is `src/dlm/ir_undef_theory.l`
(`irur-select`), verified against the Python oracle model on
`828 cases x 8 theories = 6624` selections (`out/ir_undef_theory_equiv_run.txt`).

## Measured results (`out/ir_undef_rev_bench.txt`, 61 s total)

```
IRUR-WORKER v0006 applicable=414 mut_reject=414 sem_cases=46
IRUR-WORKER v0015 applicable=414 mut_reject=414 sem_cases=46
IRUR-EQUIV cases=828 checks=6624 mismatch=0
IRUR-BASE feasible=3 selected=T0 underdet=true
IRUR-ELIM v0006 m_C-string-length.code undef T0 selected
IRUR-FINAL selected=T7 feasible=1 revisions=2 retractions=1 steps=18
           underdet=false sem_v0006=46/46 sem_v0015=44/46
           accept_v0006=414/414 accept_v0015=414/414
           exact_v0006=296 exact_v0015=290
```

Per-theory results:

| theory | rules | v0006 accept | v0006 exact | v0006 sem | v0015 accept | v0015 exact | v0015 sem |
|---|---|---|---|---|---|---|---|
| T0 | - | 414/414 | 73 | 39/46 | 414/414 | 55 | 38/46 |
| T1 | A | 414/414 | 265 | 44/46 | 413/414 | 252 | 41/46 |
| T2 | R | 414/414 | 262 | 39/46 | 414/414 | 245 | 38/46 |
| T3 | R,A | 414/414 | 300 | 46/46 | 413/414 | 287 | 43/46 |
| T4 | A,R | 414/414 | 300 | 46/46 | 413/414 | 287 | 43/46 |
| T5 | K | 414/414 | 263 | 44/46 | 413/414 | 253 | 42/46 |
| T6 | R,K | 414/414 | 297 | 46/46 | 413/414 | 287 | 44/46 |
| T7 | R,E,K | 414/414 | 296 | 46/46 | 414/414 | 290 | 44/46 |

Loop trace:
1. Compiler base: T1/T3/T4/T5/T6 fail one v0015 compiler gate
   (`m_long->string/emit.code`, `Instruction does not dominate all uses!`,
   accept 413/414); feasible = {T0, T2, T7}; selected T0 (0 rules, MDL).
2. Semantic stream eliminates T0 on `m_C-string-length.code undef` (selected
   retracted, retractions=1), then T2 on later undef counterexamples; final
   feasible = {T7}; selected T7 (R,E,K); revisions=2.
3. Selected T7 semantic: v0006 46/46, v0015 44/46. The v0015 remaining failures
   are `m_set-car.code ret` and `m_set-cdr.code ret`, outside the undef rule
   scope (the undef finding `m_gc/object-size.code` is resolved in T7).
   Compiler repair accepted 414/414 both targets; exact 296 (v0006) and 290
   (v0015).

## Pre-registration misses (kept and gated)

- `PREREG-MISS P1_compiler_all_accept_base8`: predicted all 8 theories pass
  compiler accept 414/414; 5 theories failed 413/414 on v0015
  `m_long->string/emit.code` dominance. Compiler oracle itself discriminated
  theories, so base feasible was 3.
- `PREREG-MISS P4_feasible_le2rule_46_44`: the 2-rule theory T6 (R,K) reaches
  semantic 46/46 v0006 and 44/46 v0015, but it was eliminated at the compiler
  base (413/414), so the final feasible set contains only the 3-rule T7.
  Semantic values 46/46 and 44/46 still hold for selected T7.

Passed predictions: P2 (compiler underdetermined, feasible 3), P3 (>=2
eliminations, >=1 retraction), P5 (selected compiler accept 414/414),
P6 (native selection equivalence 6624/6624).

## Gates

- `G-IR-UNDEF-THEORY-EQUIV PASS`: native Maru Lisp theory selection equals the
  Python oracle model on 828 cases x 8 theories = 6624 checks, mismatch 0.
- `G-IR-UNDEF-REVISION PASS`: revision loop output above; both PREREG-MISS
  lines are checked by the gate.
- all v0595 and earlier gates retained; suite marker `V0596-AGENT-ALL-PASS`.

## Caveats

- Oracle verdict collection uses Python + `opt` + `clang`/C harness (existing
  staged-port pattern). Admission/retraction/selection and native theory
  ranking run in Maru Lisp; this is not an end-to-end Python-free gate.
- Native equivalence is on feature summaries (defs/store-values) for all 828
  compiler mutation cases x 8 theories, not full-line native repair across all
  414 cases; existing native repair equivalence gates cover the line-repair
  mechanics on their case sets.
- Non-undef semantic cases come from the native baseline semantic benchmark and
  are theory-independent; reported 46-case totals include those 37 constant
  cases per target. Only the 9 undef cases per target constrain undef theories.
- T3/T4 model reproduces the semantic baseline (v0006 46/46, v0015 43/46 with
  the same two residual ret findings) but its compiler counts differ from the
  legacy Python repair baseline (e.g. v0015 accept 413 vs legacy 414, exact 287
  vs 290) because this experiment uses the token-feature definition model. The
  legacy gate `G-V0015-PER-FUNCTION-REPAIR` remains unchanged.
- Exact restoration is model-relative to the injected original body; semantic
  differential harness covers only its recorded input cases and is not full
  LLVM semantic equivalence.

## Full verification
`bash verify_agent.sh` completed with all v0595 and earlier gates plus new
`G-IR-UNDEF-THEORY-EQUIV PASS` and `G-IR-UNDEF-REVISION PASS`; final marker
`V0596-AGENT-ALL-PASS`. Log: `out/verify_agent_0596.txt`.
