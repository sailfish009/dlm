# dlm v0.0645 — dual-modality REPL bridge (NL dialogue + Maru Lisp)

Base: `dlm_v0.0644`; runtime `maru_v0.0027`. Prereg: `00-prereg-0645.sh`
(`00-prereg-0645.sha256`). Gate: `G-DLM-DUAL-REPL-BRIDGE`; suite
`V0645-AGENT-ALL-PASS`.

## What was built

New REPL module `src/dlm/dual_repl.l` connects natural-language dialogue and
Maru Lisp understanding/generation/execution in one DLM/Maru REPL session:

- `:dualreset`, `:dualcodelearn PATH` — learn request→Maru-code axioms
  inside REPL (3 real Maru functions from `data/maru_code_axioms.tsv`:
  `mti-min`, `mll-tok-push`, `mti-list-node?`).
- `:code REQUEST OUTFILE` — NL paraphrase → learned Maru code axiom,
  weighted by stem/idf cue support; writes Maru definition to OUTFILE.
- `:codeload PATH` — parse/analyze Maru definition in REPL (function name,
  arity, body head), store in session.
- `:dualobserve PATH` — record isolated Maru worker result into shared
  session state.
- `:talk PROMPT` — NL dialogue using REPL-learned MeowLLM structure, plus
  context follow-up (`what did it return`) from last code execution result.
- `:explain` — NL explanation from last function/arity/body head/result.
- `:dualstatus` — session turn/example/history/last state.

Python is restricted to isolated Maru worker supervision and independent
MeowLLM rule evaluation; learning/routing/session logic runs in the REPL.

## Observed

- NL dialogue (38 MeowLLM EVAL_PROMPTS through `:talk`):
  weak **36/38=94.7%**, strict **36/38=94.7%**, in-domain category
  **28/30=93.3%**, proof support positive on all 38.
- REPL ingest/status: rows 3000, categories 15; code examples 3.
- Held-out paraphrase → Maru code selection **3/3**:
  `mti-min` (support 4000, worker primary 3),
  `mll-tok-push` (4000, primary 5),
  `mti-list-node?` (3000, primary true); all isolated worker tests exact.
- `:codeload` sample `dual-inc` parsed `fn|arity|head = dual-inc|1|+`;
  worker tests `5,10` exact; result 5 observed in session.
- Session B follow-up for all 4 functions: parse **4/4**, `:talk what did
  it return` **4/4**, `:explain` **4/4**; `:dualstatus` turns **16**,
  examples **3**, history **16**.
- Gate: `G-DLM-DUAL-REPL-BRIDGE PASS`; suite `V0645-AGENT-ALL-PASS`.

## Limits / next steps

- NL side still uses learned category cue + sentence-axiom composition
  (same 38-prompt benchmark); multi-turn conversation beyond code-result
  context and free-form generation remain future work.
- Code generation is a learned request→code axiom matcher over 3 real Maru
  functions; larger code grammar/synthesis and arbitrary NL→code remain future.
- Maru execution uses an isolated worker supervised by Python; results are
  fed back as REPL observations (`:dualobserve`). The REPL process itself
  does not spawn subprocesses.
- Web `:webcycle` self-supervised acquisition and persisted session save/load
  remain future iterations.
