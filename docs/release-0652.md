# dlm v0.0652 — conversational code-task intent routing in dual REPL

Base: `dlm_v0.0651` multi-slot template induction + dual NL/Maru bridge;
runtime `maru_v0.0027`. Prereg: `00-prereg-0652.sh`
(`00-prereg-0652.sha256`). Gate: `G-DLM-CODE-TALK`; suite
`V0652-AGENT-ALL-PASS`.

## What was built

Extended `dual_repl.l` `:talk` with conversational code-task routing:
- prompts with write/create/make/generate + function are probed for a
  template or literal code match with support >= 1500 *before any side
  effect*;
- eligible prompts generate Maru code to `out/dualtalk_gen_<turn>.l` and
  return `code|fn|support|path`; low-score/hard-negative prompts fall
  back to normal web/persona/context routing;
- generated files feed into existing `:codeload`/`:dualobserve`/`:explain`/
  context-follow-up and persistence.

## Observed

- Session A fresh REPL:
  - `write a function that adds seven to a number` → `code|add7|2000|...`,
    worker `(add7 5)=12`, `(add7 10)=17`;
  - `create a maru function that multiplies a number by six and adds two`
    → `code|lin|3000|...`, body `(+ (* x 6) 2)`, worker `26,2`;
  - `make a function that puts a value at the front of a list` →
    `code|mll-tok-push|4000|...`, worker `5,1`;
- Session B fresh `:load state` only:
  - `write a function that adds eight to a number` → `code|add8|2000|...`,
    worker `12,18`;
  - `:codeload` add7 + `:dualobserve` result 12 → `:talk what did it
    return` = `it returned 12.`; `:explain` = `the function add7 takes 1
    argument. its body uses +. the last run returned 12.`;
- Session C MeowLLM state + templates: hard-negative code-like prompt
  falls back to persona; 38 EVAL_PROMPTS weak **36/38**, strict **36/38**,
  category **28/30**; no prompt hijacked into `code|`.
- Session D no-template control: `write a function that adds seven to a
  number` → fallback `hello.`.
- Gate: `G-DLM-CODE-TALK PASS`; suite `V0652-AGENT-ALL-PASS`.

## Limits

- Code-task intent detection is keyword + support-threshold scoped;
  broader intent parsing and multi-turn code editing remain future work.
- Generated files are still template/literal instances; template
  induction restrictions from v0.0651 remain.
