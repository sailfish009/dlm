# dlm v0.0654 — safe in-REPL Maru Lisp evaluator subset

Base: `dlm_v0.0653` dual NL/Maru REPL bridge + templates/edit; runtime
`maru_v0.0027`. Prereg: `00-prereg-0654.sh`
(`00-prereg-0654.sha256`). Gate: `G-DLM-INREPL-EVAL`; suite
`V0654-AGENT-ALL-PASS`.

## What was built

Added an in-REPL evaluator subset to `dual_repl.l`:
- generated/loaded definitions (`:code`, `:codeload`, `:talk` edit) are
  registered in `pv-dual-fns`;
- `:dualapply FN ARG...` evaluates a registered function body inside the
  DLM/Maru REPL with fuel limit (500) and returns `apply|fn|ok|value` or
  `apply|fn|error|reason`;
- supports arithmetic `+ - * /`, comparisons/equality, `if`, `not`,
  `list/cons/car/cdr/pair?/null?`, function calls, `true`/`()` values;
- successful apply updates `pv-dual-last-result` so `:talk what did it
  return` and `:explain` use the in-REPL result;
- function table persists via dual state save/load hooks.

No external Maru worker subprocess is used in this gate; Python only
drives the REPL and reads outputs.

## Observed

- Session A fresh REPL:
  - `dualapply add7 5` → `add7|ok|12`, `dualapply add7 10` → `17`;
  - `:talk what did it return` → `it returned 12.`;
  - `:explain` → `the function add7 takes 1 argument. its body uses +.
    the last run returned 12.`;
  - talk edit `change 7 to 9` then `dualapply add9 5` → `14`;
  - `lin` `(+ (* x 6) 2)`: `dualapply lin 4` → `26`; talk edit
    `replace 6 with 4` then `dualapply lin 3` → `14`;
  - `:codeload dual-div` → dualapply `8 2` =4; `4 0` =
    `error|div0`; `nofn 1` = `error|unknown-fn`; `dual-div 4` =
    `error|arity`.
- Session B fresh `:load state` only: `dualapply add9 5`=14,
  `lin 3`=14, `dual-div 8 2`=4; no learning commands.
- Session C fresh control: `dualapply add7 5` →
  `add7|error|unknown-fn`.
- Gate: `G-DLM-INREPL-EVAL PASS`; suite `V0654-AGENT-ALL-PASS`.

## Limits

- Evaluator subset supports the arithmetic/list/condition fragment used by
  learned templates; recursion/lambda/mutation/error hierarchy etc remain
  future work.
- Fuel limit prevents unbounded execution; unsupported forms return
  `error|unknown-fn` or error reasons.
