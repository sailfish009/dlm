# dlm v0.0658 — compound code-task pipeline in one talk turn

Base: `dlm_v0.0657` dual NL/Maru REPL bridge with web coreference; runtime
`maru_v0.0027`. Prereg: `00-prereg-0658.sh`
(`00-prereg-0658.sha256`). Gate: `G-DLM-CODE-TASK-PIPE`; suite
`V0658-AGENT-ALL-PASS`.

## What was built

Added compound `:talk` pipeline for a single utterance containing both
code generation and evaluation:
- splits prompt at earliest `" and <evaluate|run|apply|call|compute>"`;
- prefix is probed/generated via template/literal code axioms (side-effect
  safe), suffix extracts args after `" on "` using learned number tokens;
- calls the generated function via in-REPL evaluator and returns
  `task|fn|support|path|status|value`;
- updates last result/context/history; code files preserved.

## Observed

- Session A fresh:
  - `write a function that adds seven to a number and evaluate it on 5`
    → `task|add7|2000|...|ok|12`, file `(define-function add7 (x) (+ x 7))`;
    follow-up `:talk what did it return` → `it returned 12.`;
  - `create a function that multiplies a number by six and adds two and
    run it on 4` → `task|lin|3000|...|ok|26`, file
    `(define-function lin (x) (+ (* x 6) 2))`;
  - `make a function that adds eight to a number and apply it on ten` →
    `task|add8|2000|...|ok|18`, file
    `(define-function add8 (x) (+ x 8))`;
- Session B fresh `:load state` only:
  - `write a function that subtracts four from a number and run it on 9`
    → `task|sub4|2500|...|ok|5`;
  - `evaluate add7 on 7` → `eval|add7|ok|14`;
  - no learning/codeload commands.
- Session C MeowLLM state + templates:
  - 38 EVAL_PROMPTS weak **36/38**, strict **36/38**, category **28/30**;
  - task/eval/code hijack **0**.
- Session D no-template control:
  - compound prompt → fallback `hello.`.
- Gate: `G-DLM-CODE-TASK-PIPE PASS`; suite `V0658-AGENT-ALL-PASS`.

## Limits

- Compound splitting supports "and <evalverb>" + "on <numeric args>"
  patterns; general multi-step plans (edit→run→explain, loops, conditional
  execution) remain future work.
- Evaluation runs over the learned template/axiom functions and bounded
  in-REPL evaluator subset.
