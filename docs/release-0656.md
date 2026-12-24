# dlm v0.0656 — conversational execution intent via in-REPL evaluator

Base: `dlm_v0.0655` in-REPL recursion/let evaluator + dual NL/Maru bridge;
runtime `maru_v0.0027`. Prereg: `00-prereg-0656.sh`
(`00-prereg-0656.sha256`). Gate: `G-DLM-TALK-EVAL`; suite
`V0656-AGENT-ALL-PASS`.

## What was built

Extended `:talk` with execution intent routing:
- prompts containing evaluate/run/apply/call/compute and a registered
  function name (or `it` referring to last function) extract learned
  numeric args;
- calls the in-REPL evaluator via `dual-apply-fn` and returns
  `eval|fn|ok|value` or `eval|fn|error|reason`;
- successful eval updates last result/context; failure returns error and
  preserves state; route applies before edit/code/web/persona routing.

## Observed

- Session A:
  - `evaluate add7 on 5` → `eval|add7|ok|12`;
  - `:talk what did it return` → `it returned 12.`;
  - `run it on 10` → `eval|add7|ok|17`;
  - `evaluate lin on 4` → `eval|lin|ok|26`;
  - `evaluate dual-div on 8 2` → `eval|dual-div|ok|4`;
  - `evaluate dual-div on 4 0` → `eval|dual-div|error|div0`;
  - `evaluate dual-div on 4` → `eval|dual-div|error|arity`;
  - `evaluate dual-let-add on 3 and 4` → `eval|dual-let-add|ok|10`.
- Session B fresh `:load state` only:
  - add7 5=12, let-add 3/4=10, run add7 10=17; no learning/codeload.
- Session C MeowLLM state + templates:
  - 38 EVAL_PROMPTS weak **36/38**, strict **36/38**, category **28/30**;
  - eval/code route hijack **0**.
- Session D no-function control: `evaluate add7 on 5` → fallback
  `hello.` (no eval route).
- Gate: `G-DLM-TALK-EVAL PASS`; suite `V0656-AGENT-ALL-PASS`.

## Limits

- Execution intent is keyword + function-name + numeric-arg scoped;
  free-form argument expressions, natural-language unit tests, and
  arbitrary code execution remain future work.
