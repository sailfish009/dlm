# dlm v0.0618 — bounded DLM-native synthesis of a Maru Lisp gate helper

Base: `dlm_v0.0617`. Prereg: `00-prereg-0618.sh`
(`00-prereg-0618.sha256`).

## Goal

Test whether DLM itself can write a Maru Lisp test-gate helper inside the DLM
REPL, execute the generated source in a fresh Maru process, and pass held-out
checks without Python performing synthesis.

## Implementation

- `src/dlm/selfcode_gate.l`:
  - fixed Maru Lisp skeleton + hole grammar for `sc-marker-val (line tag)`;
  - DLM-native enumeration of hole assignments (`prefix`, `suffix`, `from`,
    `lenmode`, `offset`, `closer`);
  - training examples with expected values; early counterexample rejection;
  - winner emitted as real Maru Lisp source via `file-open`/`wstr`/`wq` to
    `out/selfcode_sc_marker_val.l`;
  - REPL commands `:scsynth PATH`, `:scstatus`, `:scsource`.
- `src/agent/selfcode_gate_run.l`: actual DLM REPL stdin driver.
- `src/agent/selfcode_marker_oracle_run.l`: independent fresh-Maru holdout
  oracle that loads the generated `.l` and emits `@@SC-CASE name|value@@`.
- `tools/run_selfcode_gate_bench.py`: only drives the synthesis REPL, runs the
  fresh Maru oracle, and checks parity with Python regex expectations.

## Observed

- Synthesis: `found yes attempts 10 file out/selfcode_sc_marker_val.l`.
  DLM rejected 9 candidates before accepting the first training-consistent
  hole assignment.
- Generated source (actual Maru Lisp):
```lisp
(define-function sc-marker-val (line tag)
  (let ((p (str-index-of line (concat-strings "@@" tag " ") 0)))
    (if (< p 0) ""
      (let* ((s (+ p (string-length tag) 3))
             (e (str-index-of line "@@" s)))
        (if (< e 0) "" (sc-substr line s e))))))
```
- Fresh Maru oracle: `cases=10 parity=10/10`.
  - valid: `topic-acid`, `sources-two`, `cmd-value`, `answer-space`,
    `leading-text`, `empty-value`;
  - negative controls: `absent-tag`, `malformed-no-close`, `no-marker`,
    `other-tag-prefix` all return `""`.
- `G-SELFCODED-MARU-GATE PASS`, `V0618-AGENT-ALL-PASS`.

## Targeted regressions (PASS)

- `G-WEB-DIALOG-CONV` (v0.0617 live web dialogue gate): PASS.
- `G-DED-LANG-BRIDGE`: PASS.

## Honest limits

- This is a bounded hole-grammar synthesis experiment with a hand-specified
  skeleton, not general arbitrary Maru Lisp program synthesis.
- Python remains the REPL stdin driver and independent parity oracle during
  this experiment; synthesis, search, source emission and evaluation logic are
  in DLM/Maru Lisp.
- Generated helper currently handles `@@TAG value@@` transcript markers and
  calls the DLM-provided `sc-substr` runtime helper.
- Full `verify_agent.sh` (~1 h+) was not rerun; targeted new/regression gates
  above were run.
