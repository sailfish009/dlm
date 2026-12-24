# dlm v0.0657 — web-grounded multi-turn coreference follow-ups

Base: `dlm_v0.0656` conversational execution + `dlm_v0.0648`
web-grounded talk; runtime `maru_v0.0027`. Prereg:
`00-prereg-0657.sh` (`00-prereg-0657.sha256`). Gate:
`G-DLM-WEB-COREF`; suite `V0657-AGENT-ALL-PASS`.

## What was built

Extended `dual_repl.l` `:talk` web routing for pronoun/coreference
follow-ups:
- exact follow-up patterns (`what is it/that/this`, `where is it`,
  `who is it`, `tell me more/about it`) use `pv-wd-last-topic` to rewrite
  the query as intent + last topic and call `wd-ask-core`;
- answer remains `web|topic|facts|sources|answer`; direct web questions
  (`what is/tell me about/what are/where is/who is`) remain supported;
- strict phrase match avoids hijacking general eval prompts containing
  "that" (e.g., "what is that outside the window").

## Observed

- Session A (Meow state + two `:webcycle 4 0` cycles):
  - `what is water` → `web|water|2|Water|...`
  - `tell me more about it` → `web|water|2|Water|...`
  - `where is it` → `web|water|1|Water|water is in atoms.`
  - `what is atom` → `web|atom|2|Atom|...`
  - `tell me about it` → `web|atom|2|Atom|...`
  - `where is it` → `web|atom|1|Atom|atom is in matter.`
  - `what is zebra` → persona fallback;
  - 38 MeowLLM EVAL_PROMPTS weak **36/38**, strict **36/38**, category
    **28/30**, web hijack **0**;
  - final `what is water` saved last topic.
- Session B fresh `:load state` only:
  - `tell me more about it` → `web|water|2|Water|...`;
  - `where is it` → `web|water|1|Water|...`;
  - webstatus restored `2|29|28|8|29|29|8|0`; no webcycle/wdcollect.
- Session C no-web control: `tell me more about it` → `hello.` fallback.
- Gate: `G-DLM-WEB-COREF PASS`; suite `V0657-AGENT-ALL-PASS`.

## Limits

- Coreference is phrase-scoped to explicit follow-up patterns and uses the
  last web topic; broader dialogue coreference/entity tracking remains
  future work.
- Web facts remain self-consistency-checked templates, not external truth.
