# DLM v0.0598 — Python-free native oracle collection for undef mutation, CFG dominance, opt and C-harness semantic differential

Base: `dlm_v0.0597`. Pre-registration: `00-prereg-0598.sh` / `.sha256`
(sha256 `c724e59d509f17f13bbfc3ccceb00c7761b62c0c38e0d277b31dfffa51a1092a`).

## Native oracle components

- `data/harnesses/*.c` + `data/harnesses/manifest.l`: 18 C harness sources
  extracted from the 0597 semantic benchmark (provenance generator:
  `tools/gen_ir_undef_oracle_ref.py`, not invoked by the native gate).
- `src/dlm/ir_undef_oracle.l`:
  - fixed tokenizer with `%"[^"]+"\**` and arithmetic flag (`nsw`/`nuw`/`exact`)
    skip; pb-compatible `defs_in_body`, `ssa_operands`, `pointerish`
  - native `uro-mutate-undef` (load/gep candidate + fallback) producing
    `(broken-lines meta-line orig-token)` with original blank lines preserved
  - native CFG block graph, reachability and dominator fixed point; 5-field
    `(name ty op lit dom)` candidate features
  - native `opt -passes=verify -disable-output` verdict via
    `run-program "/bin/sh" "-c"` (exit code marker `__RC:`)
  - native `clang -x ir -c` + `clang -fno-builtin -c harness.c` + link +
    `timeout 5 exe > out` capture; `__RC!=0` or timeout is semantic failure
  - cached declaration list built once per source (`uro-build-decls`);
    isolated modules use transitive referenced global selection + type lines +
    cached declarations (matching Python isolation shape) and a per-function
    cached prefix file so each variant writes only its body
  - per-function candidate dedup cache: `(chosen-rep . opt-ok)` for opt and
    `(chosen-rep . semantic-match)` for C harness runs
- `src/agent/ir_undef_oracle_sample_run.l`: native sample driver (compiler54 +
  semantic18).
- `src/agent/ir_undef_oracle_full_run.l`: native full 414×2 compiler-oracle
  timing driver (all 11 theories, broken opt + cached unique repaired reps).
- Reference fixture `out/ir_undef_oracle_ref.l`: generated from 0597 worker
  JSON (`out/ir_undef_worker_v0006.json` sha
  `4e3c7e4d…`, `out/ir_undef_worker_v0015.json` sha `2793d21f…`), pinned
  verdicts used by the zero-Python gate.

## Sample equivalence (zero Python in gate)

`G-IR-UNDEF-NATIVE-ORACLE-EQUIV` invokes only Maru Lisp (plus external
opt/clang/C binaries via run-program; no Python command). Measured
(`out/ir_undef_oracle_sample_run.txt`, runtime **176 s**):

```
URO-C54 mut_mis 0 sel_mis 0 sel 594 broken_reject 54/54 repaired_accept 594/594
URO-S18 mut_mis 0 orig_match 18/18 verdict_mis 0 verdict 198/198 pass 160
```

- compiler sample 54 = first 27 applicable undef cases from v0006 + first 27
  from v0015:
  - mutation meta (line, orig token) mismatch 0/54
  - theory selection 594/594 (54×11) matches 0597 Python oracle expected reps
  - broken `opt` reject 54/54; repaired `opt` accept 594/594
- semantic oracle: 9 undef-mutable functions ×2 targets = 18 function-target
  cases (theory-dependent undef class of the 18-function/46-case harness set):
  - mutation meta mismatch 0/18
  - native original output vs 0597 `orig_outputs` 18/18
  - C-harness semantic verdicts across 11 theories 198/198 match 0597
    failure sets (pass count 160/198)
  - crash/timeout wrapper: `timeout 5` and `__RC!=0` treated as false.

## Full 414 native opt timing (P5)

`src/agent/ir_undef_oracle_full_run.l` ran all 414 applicable undef cases
for both targets, all 11 theories, broken opt + cached unique repaired opt
(`out/ir_undef_oracle_full_run.txt`):

```
FULL-EPOCH start 1797763353
FULL-ROW (tag v0006 applicable 414 broken_reject 414 accept 4523 total 4554 unique_rep 783 exact 2936 exact_arr (70 264 259 299 299 262 296 295 297 299 296))
FULL-ROW (tag v0015 applicable 414 broken_reject 414 accept 4523 total 4554 unique_rep 830 exact 2843 exact_arr (56 255 246 290 290 256 290 289 291 290 290))
FULL-TOTAL applicable 828 broken_reject 828/828 accept 9046/9108 unique_rep_opt_calls 1613 opt_calls_total 2441 exact 5779
FULL-EPOCH end 1797764318
```

- collection epoch delta: **965 s** (start/end markers after source prep;
  total driver wall includes source parse/prep ~2 min on top). P5 hypothesis
  (>300 s due shell/Maru overhead) is confirmed; 2441 external opt calls
  (828 broken + 1613 unique repaired candidates; candidate dedup saved
  9108-1613 = 7495 repeated opt invocations across theories).
- Observation/caveat: full native selection+isolation produced
  `accept 9046/9108` (62 repaired-opt failures) and exact 5779, whereas the
  0597 Python oracle had 9108/9108 accept; per-target exact arrays differ on
  T0/T2/T8/T10. The 54-case sample equivalence and 18-case semantic
  equivalence are exact; full 414 residual discrepancies remain a follow-up
  audit item (full selection-vs-oracle check was not gated in this version).
  A separate diagnostic (`out/ir_undef_full_selection_diag.txt`) compared native
  features/selection against the full 0597 selection fixture: 9108 checks,
  20 mismatches, all in D-augmented theories T8/T9/T10 on 6 functions
  (`m_sigc-walk.code`, `m_posix/write.code`, `m_array-insert.code`,
  `m_string-insert.code`, `m_memory-block/insert.code`,
  `m_symbol->string.code`); T0-T7 matched 0597 selection expected on all
  828 cases. This localizes the full residual discrepancy to native CFG
  dominance/D implementation; follow-up is to align it with the 0597 Python
  dominator fixed point and re-measure full opt acceptance.


## Predictions and gates

- P1 native mutation/selection equivalence 54 sample: PASS (0 mismatch, 594/594)
- P2 native compiler54 opt verdicts: PASS (54/54 reject, 594/594 accept)
- P3 native semantic18: PASS (18/18 originals, 198/198 verdicts)
- P4 native sample driver runtime <= 300 s: PASS (176 s)
- P5 full 414 timing: see above
- new gate `G-IR-UNDEF-NATIVE-ORACLE-EQUIV PASS`; all 0597 and earlier gates
  retained; suite marker `V0598-AGENT-ALL-PASS`.

## Caveats

- External verifiers (`opt`, `clang`, linked C binaries) are OS subprocesses;
  mutation, repair selection, isolation, invocation setup, result parsing and
  the revision loop are native Maru Lisp. No Python runs inside the new gate.
- Reference fixture was derived offline from the 0597 Python-collected worker
  JSON (pinned SHAs); it is an oracle-verdict fixture, not an external ground
  truth.
- Semantic oracle covers the 9 undef-mutable functions ×2 targets (18
  function-target cases); non-undef classes of the 46-case semantic set remain
  covered by the pre-existing 0597 baseline gates.
- Full 414 timing driver measures native opt collection for all 11 theories
  with candidate dedup; it does not include semantic harness execution.
- Exact-output/native selection equivalence was verified on the 54 compiler
  sample and 18 semantic function-target cases; full 414 selection is measured
  by aggregate accept/exact counts in the timing driver.

## Full verification
`bash verify_agent.sh` completed with all 0597 and earlier gates plus
`G-IR-UNDEF-NATIVE-ORACLE-EQUIV PASS` (zero Python invocation in the gate
command; external opt/clang/C binaries only); final marker
`V0598-AGENT-ALL-PASS`. Log: `out/verify_agent_0598.txt`.
