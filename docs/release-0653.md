# dlm v0.0653 — conversational multi-turn Maru code edit

Base: `dlm_v0.0652` conversational code-task routing + v0.0651
multi-slot templates; runtime `maru_v0.0027`. Prereg:
`00-prereg-0653.sh` (`00-prereg-0653.sha256`). Gate: `G-DLM-CODE-EDIT`;
suite `V0653-AGENT-ALL-PASS`.

## What was built

Extended `:talk` with multi-turn code edit:
- when `pv-dual-last-code` exists and prompt contains `change`/`replace`
  with >=2 learned number tokens (digits or learned number words), replaces
  old numeric literal in last code body and/or function-name suffix with
  new number;
- writes `out/dualedit_<turn>.l`, updates session last code/fn/arity/head,
  returns `edit|fn|path`, records history, persists via existing dual
  state save/load;
- other prompts retain code-talk/web/persona routing.

## Observed

- Session A:
  - code-talk `add7` → `change 7 to 9` → `add9` `(+ x 9)`, worker `14,19`;
    `change 9 to 12` → `add12` `(+ x 12)`, worker `15,22`;
  - multi-slot code-talk `lin (+ (* x 6) 2)`, worker `20,2`;
    `replace 6 with 4` → `(+ (* x 4) 2)`, worker `14,2`;
    `replace 2 with 5` → `(+ (* x 4) 5)`, worker `17,5`;
  - all 6 file paths distinct, all worker exact; state saved.
- Session B fresh `:load state` only:
  - `:talk explain the function` → `the function lin takes 1 argument.
    its body uses +.`;
  - `:talk change 4 to 7` → `lin` `(+ (* x 7) 5)`, worker `26,5` exact.
- Session C MeowLLM state + templates + last code:
  - 38 EVAL_PROMPTS weak **36/38**, strict **36/38**, category **28/30**;
  - no prompt hijacked into code/edit route.
- Session D no-last-code control: `:talk change 7 to 9` → `hello.`
  fallback.
- Gate: `G-DLM-CODE-EDIT PASS`; suite `V0653-AGENT-ALL-PASS`.

## Limits

- Edit intent is keyword + number-token scoped; general semantic code
  editing, structural rewrite, and worker-driven automatic repair remain
  future work.
- Generated code is still template/axiom instances and is validated by the
  external isolated worker.
