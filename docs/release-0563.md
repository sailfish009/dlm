# dlm 0.0563 — Maru REPL/Lisp-native axiom learning and inference

Tree from dlm_v0.0562. Wires the axiom-dialogue layer into the actual DLM
REPL stdin stream and adds Lisp-native compiled rule inference.

## Added
- `src/agent/agent.l`: `*extra-meta-dispatch*` hook and `:axiom` command
  branch in `meta-line` (existing REPL command parser); `:help` lists axiom.
- `src/agent/axiom_dialog.l`:
  - `:axiom llm|web|confirm|deny|counterexample|query|summary|refresh|prove|form|log`
    REPL commands via `ax-meta-line` (installed in hook).
  - `ax-prove`: kernel `p-prove` + `p-proof-check` for a rule goal.
  - `ax-compile-rule`: returns a Lisp closure `(lambda (args) (ax-prove rule args))`
    usable in Maru Lisp REPL (`define axgp ...; (axgp (list "a" "c"))`).
  - `ax-rule-form`: `un` homoiconic form that round-trips via `(eval (un rule))`.
- `src/agent/axiom_repl_run.l`: headless REPL driver (calls `(dlm 'repl)`,
  reads stdin lines, then reports axiom summaries, holds, log, closure proof,
  un/eval roundtrip).

## G-AXIOM-REPL gate (actual stdin REPL loop)
Input lines: `:observe a b`, `:observe b c`, `:axiom llm A2`,
`:axiom web G https://example.test/kin`, `:axiom query G A2`,
`:axiom deny A2 wrong definition`, `:axiom confirm G definition parent of parent`,
`:axiom prove G a c`, `:axiom summary G`, `:axiom log`.
Results:
- `AX-REPL-OUT (repl sentences 0 ok 0 other 0 commands 10 atoms 6)`.
- G paper status `axiom axiom web 1 llm 0 human 1 reject 0 admitted true`;
  A2 `rejected human-deny ...`; `holds grandparent(a,c)` true; log 5.
- Lisp closure proof: `AX-REPL-CLOSURE (ok (atom grandparent (a c))
  (pr 2 ... ) true)`; form roundtrip `AX-REPL-FORM-RT true`.
- Full `bash verify_agent.sh` -> `V0563-AGENT-ALL-PASS` (with G-AXIOM-DIALOG
  and G-AXIOM-REPL).

## Remaining REPL maximization
- Persist `pv-axioms`, `pv-ax-log`, `pv-ax-sources` in save/load/replay.
- `:axiom` ingestion from real LLM/web HTTPS (provenance) and interactive
  `:why`/`:trace` proof display; macros/`define-form` synthesis from admitted
  axioms.
