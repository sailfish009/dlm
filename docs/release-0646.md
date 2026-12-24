# dlm v0.0646 — dual REPL session persistence across fresh processes

Base: `dlm_v0.0645` dual NL/Maru REPL bridge; runtime `maru_v0.0027`.
Prereg: `00-prereg-0646.sh` (`00-prereg-0646.sha256`). Gate:
`G-DLM-DUAL-PERSIST`; suite `V0646-AGENT-ALL-PASS`.

## What was built

Added `:save`/`:load` hook persistence for both REPL-learned layers:

- `meow_deduce.l` serializes learned cue axioms, sentence axioms, output
  word tables, keyword tables, counts and status via `ax-write-val`
  (`pv-md-saved-*` variables) and rebuilds hash tables on load.
- `dual_repl.l` serializes dual session state (turns, history, last code /
  function / arity / body head / result, learned request→code examples)
  and rebuilds the request-df table on load.
- Context follow-up (`:talk what did it return` / `what does it return`) is
  now phrase-scoped so general prompts containing "function" or "return"
  still route to the learned NL dialogue model.

## Observed

- Session A1: fresh REPL ingests Meow 3000 rows/15 categories, learns 3
  code axioms, generates 3 code files; state file **144,015 bytes**
  (`pv-md-saved-cue` present). Worker tests for all 3 generated functions
  exact; A1 53.8 s.
- Session A2: fresh REPL `:load state_A`, `:codeload persist_gen_0.l` +
  `:dualobserve 3`; saves **144,160-byte** state_B; load 5.67 s.
- Session B: fresh REPL loads state_B ONLY (no `:meowingest`, `:meowfit`,
  `:dualcodelearn`):
  - `:meowstatus` loaded rows **3000**, cats **15**;
  - 38 `:talk` prompts → weak **36/38=94.7%**, strict **36/38=94.7%**,
    category **28/30=93.3%**, proof support positive all;
  - held-out code paraphrase regenerated `mti-min` (support 4000);
  - `:talk what did it return` → **it returned 3.**;
  - `:explain` → `the function mti-min takes 2 arguments. its body uses if.
    the last run returned 3.`;
  - loaded+new session status turns **46**, examples **3**, history **46**;
    B took **5.14 s**.
- Session C: fresh REPL without load: meow rows 0 cats 0; `:talk` fallback
  **hello.** (1.23 s).
- Gate: `G-DLM-DUAL-PERSIST PASS`; suite `V0646-AGENT-ALL-PASS`.

## Limits / next steps

- Persistence uses DLM's kernel `:save`/`:load` hooks and `ax-write-val`;
  state files are ~144 KB for the 3000-row Meow subset.
- Context follow-up remains phrase-scoped; broader multi-turn semantics and
  free-form NL generation remain future work.
- Web `:webcycle` self-supervised acquisition and code grammar expansion
  remain future iterations.
