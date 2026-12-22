# DLM v0.0575 — compiler-verifier-guided deductive IR repair

Base: `dlm_v0.0574`. This is the first experiment under the direction: use
Maru Lisp for mechanical learning/checking steps, and use LLVM compiler errors
as an external verification signal for deductive learning quality.

## Setup
- **Mechanical Maru Lisp layer** (`src/dlm/ir_repair.l`):
  - emits LLVM IR text from the structured 3-function real Maru subset
    (`memset`, `strlen`, `m_caar.code`);
  - applies four fixture mutations (`phi`, `brtype`, `undef`, `missing-ret`)
    and four mechanical repair primitives;
  - runs the proof-graph checker on arbitrary structured fixtures.
- **Compiler oracle** (`tools/run_ir_repair_bench.py`):
  - `opt -passes=verify -disable-output` and `clang -x ir -c` verify the
    emitted textual LLVM IR;
  - training cases (`memset`/`strlen`) choose a repair rule using proof +
    compiler verdict; heldout cases (`strlen`/`memset`/`m_caar.code` instance
    split) apply the selected class rule;
  - exact restoration to the valid fixture is checked as an oracle, with the
    fact that this reference is our own fixture disclosed.
- **Prereg**: `00-prereg-0575.sh`, `00-prereg-0575.sha256`.

## Result
- valid fixture: proof ok, `opt` ok, `clang` ok.
- 8 broken cases (4 train + 4 heldout): proof fails and `opt` fails, 8/8.
- learned mapping from training: `phi->phi`, `br->brtype`,
  `undef->undef`, `ret->ret`.
- heldout: 4/4 proof ok, `opt` ok, `clang` ok, exact restoration.
- wrong-rule controls on heldout: 12/12 rejected by proof or compiler.
- **discovered proof-checker gap**: before the fix, the v0.0574
  `ir-check-phi` accepted `strlen` phi with duplicate predecessor labels
  `[entry, entry]` while `opt` rejected it with
  `PHI node entries do not match predecessors!`. Adding a duplicate-predecessor
  check to `src/dlm/ir_proof.l` made the proof checker reject it
  (`phi duplicate predecessor entry at loop`); this is the concrete
  compiler-to-proof quality improvement from this experiment.
- gate: `G-COMPILER-VERIFIED-IR-REPAIR PASS`; suite marker
  `V0575-AGENT-ALL-PASS`.

## Prereg count miss (kept honest)
- The prereg text wrote `heldout 2/2` and `wrong controls 6/6` by counting
  classes; the benchmark actually has four heldout cases and 12 wrong
  controls (all 4/4 and 12/12 passed). The gate and JSON record
  `PREREG-MISS heldout_prereg_2_actual_4,wrong_controls_prereg_6_actual_12`.
- Pilot observation preceded the prereg: the duplicate-phi gap was observed
  before `00-prereg-0575.sh` was written; the prereg covers the final post-fix
  gate and this disclosure is explicit.

## Honest limits
- Three real functions, four synthetic single-error mutation classes, one
  compiler version (LLVM 23), and our own valid fixture as exact oracle.
- Compiler verification proves well-formedness/type/CFG-phi validity; it does
  not prove semantic preservation of arbitrary transformations. Exact
  restoration here is a small fixture oracle, and no world-truth claim is made.
- The repair primitives are hand-authored mechanical rules in Maru Lisp; the
  learned part is rule selection and validation, not yet open-ended rule
  invention. Larger error families and held-out real compiler bugs are needed
  before claiming general deductive-learning improvement.
