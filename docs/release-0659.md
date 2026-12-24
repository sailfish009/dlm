# dlm v0.0659 — logic forms in in-REPL evaluator + command routing fix

Base: `dlm_v0.0658` compound code-task pipeline + in-REPL evaluator;
runtime `maru_v0.0027`. Prereg: `00-prereg-0659.sh`
(`00-prereg-0659.sha256`). Gate: `G-DLM-EVAL-LOGIC`; suite
`V0659-AGENT-ALL-PASS`.

## What was built

- Added short-circuit `and` / `or` and `cond` clauses to the in-REPL
  evaluator (`dual-eval-and`, `dual-eval-or`, `dual-eval-cond`).
- Fixed `web_dialog.wd-input-hook` so colon-prefixed commands containing
  `?` in a function name (e.g., `mll-ws?`) are dispatched to the command
  hook instead of being intercepted as web questions.
- Tested real DLM functions `mll-ws?` and `mll-delim?` plus a `cond`
  function `dual-sign`, loaded via `:codeload`.

## Observed

- Session A fresh:
  - `dualapply mll-ws? 32` → `mll-ws?|ok|true`
  - `dualapply mll-ws? 65` → `mll-ws?|ok|()`
  - `dualapply mll-delim? 40` → `mll-delim?|ok|true`
  - `dualapply mll-delim? 65` → `mll-delim?|ok|()`
  - `dualapply dual-sign -5` → `-1`; `0` → `0`; `5` → `1`
  - `@@WD-TURN` web hook interception: **False** (0)
  - state saved with function table.
- Session B fresh `:load state` only:
  - `mll-ws? 9` → `true`; `mll-delim? 59` → `true`;
    `dual-sign -10` → `-1`; no codeload/learning commands.
- Session C fresh control: `mll-ws? 32` → `error|unknown-fn`.
- Gate: `G-DLM-EVAL-LOGIC PASS`; suite `V0659-AGENT-ALL-PASS`.

## Limits

- Evaluator remains a bounded subset (no lambda, mutation, string
  operations, full error hierarchy).
- Colon command-routing fix preserves web input hook for non-colon
  question lines; web QA behavior was revalidated separately in v0657.
