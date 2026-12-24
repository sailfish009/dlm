# dlm v0.0648 — web-grounded natural-language dialogue routing

Base: `dlm_v0.0647` recursive webcycle + `dlm_v0.0646` persisted dual
MeowLLM/Maru state (`out/dual_state_B.l`); runtime `maru_v0.0027`.
Prereg: `00-prereg-0648.sh` (`00-prereg-0648.sha256`). Gate:
`G-DLM-WEBTALK`; suite `V0648-AGENT-ALL-PASS`.

## What was built

Extended `dual_repl.l` `:talk` routing for loaded web facts:
- prompts starting with `what is ` / `tell me about ` / `what are ` are
  checked with loaded `wd` facts via `wd-ask-core`;
- if facts > 0 and not abstain, response is encoded
  `web|topic|facts|sources|answer` and recorded as `webtalk` in
  shared dual history; otherwise the existing persona / code-context
  routing continues unchanged;
- web cycle facts are loaded by `:webcycle` and persisted through
  `:save`/`:load` (`wd-write-state` + dual history save).

## Observed

- Session A (`:load dual_state_B.l`, `:webreset`, two `:webcycle 4 0`
  cycles):
  - before cycles: `:talk what is atom` used persona fallback
    (`nonsense_questions|...`);
  - cycle self-tests: 29 total, pass 28, fail 1 (`kind`), 8 pages/29 obs;
  - after cycles:
    - `:talk what is atom` → `web|atom|2|Atom|atom is in matter. atom is piece.`
    - `:talk tell me about water` → `web|water|2|Water|water is in atoms. water is compound.`
    - `:talk what is zebra` → persona fallback (no web facts)
    - `:talk what did it return` → `it returned 3.`
    - `:talk hey miso are you there` → learned persona response
  - MeowLLM 38 EVAL_PROMPTS after web loading: weak **36/38**, strict
    **36/38**, category **28/30** unchanged.
  - `:save out/webtalk_state.l`; A took 19.91 s.
- Session B fresh `:load webtalk_state.l` only (no webcycle/wdcollect):
  - `:webstatus` loaded `2|29|28|8|29|29|8|0`;
  - `:talk what is atom` / `tell me about water` reproduced web answers
    with sources;
  - `:talk what did it return` → `it returned 3.`;
  - `:dualstatus` loaded+new turns `52`, examples `3`, history `54`,
    last `mti-min/3`; B took 2.66 s.
- Session C fresh control no load: webstatus all zero, `:talk what is atom`
  → `hello.`; C took 1.37 s.
- Gate: `G-DLM-WEBTALK PASS`; suite `V0648-AGENT-ALL-PASS`.

## Limits / next steps

- Web-grounded routing is question-pattern scoped and uses loaded `wd`
  facts/templates (self-consistency baseline, not external truth).
- Persona fallback remains learned MeowLLM sentence-axiom composition;
  free-form multi-turn semantic coreference and web/code joint training
  remain future work.
- Live fetch depends on network with cached corpus fallback.
