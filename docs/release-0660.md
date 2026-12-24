# dlm v0.0660 — conversational session memory summary

Base: `dlm_v0.0659` dual NL/Maru REPL bridge + evaluator; runtime
`maru_v0.0027`. Prereg: `00-prereg-0660.sh`
(`00-prereg-0660.sha256`). Gate: `G-DLM-SESSION-MEMORY`; suite
`V0660-AGENT-ALL-PASS`.

## What was built

Extended `dual_repl.l` `:talk` with session memory summary over shared
`pv-dual-history`:
- triggers: "what do you remember", "summarize our conversation",
  "what have we done", "session summary", "what did we do";
- counts history tags into web (webcycle/webtalk), code
  (code/codetalk/edit/edittalk), eval (apply/evaltalk), and total;
- returns `memory|total|web|code|eval|lastfn|lastresult|lasttopic`;
- records itself as `memory` in history; persists via existing dual
  state save/load.

## Observed

- Session A mixed session:
  - webcycle 4 + webtalk water (web 2)
  - code-talk add7 + edit add9 (code 4 including talk records)
  - evaluate add9 on 5=14 (eval 2)
  - `:talk what do you remember` → **`memory|8|2|4|2|add9|14|water`**;
- Session B fresh `:load state` only:
  - memory includes prior memory record: **`memory|9|2|4|2|add9|14|water`**
  - no learning/webcycle commands.
- Session C fresh empty control:
  - `:talk what do you remember` → **`memory|0|0|0|0|||`**.
- Session D MeowLLM state + templates:
  - 38 EVAL_PROMPTS weak **36/38**, strict **36/38**, category **28/30**;
  - memory/code/eval hijack **0**.
- Gate: `G-DLM-SESSION-MEMORY PASS`; suite `V0660-AGENT-ALL-PASS`.

## Limits

- Memory summary reports shared history counts and last state; semantic
  recall of arbitrary earlier content/src files remains future work.
- Trigger phrases are explicit; open-ended "remember when..." queries
  remain future work.
