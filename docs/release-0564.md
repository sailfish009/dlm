# dlm 0.0564 — Maru v0.0006 brevity pack wired into DLM

Base: dlm_v0.0563. External Maru dependency upgraded from
`/research/maru_v0.0002` to `/research/maru_v0.0006`.

## Changes
- `tools/maru_env.sh`, `tools/maru_runtime.py`, `README.md`: default
  `MARU_ROOT=/research/maru_v0.0006`.
- `src/agent/axiom_dialog.l`: adopts the additive Maru v0.0006 forms
  (`let1`, `:=`, `do`, `if*`) in dialogue logging, entry creation, web/confirm/
  verdict/refresh branches, proof result handling, and `:axiom` parsing.
  Kernel behavior and return shapes are unchanged.
- `src/agent/test_brevity_dlm.l`: exercises `do`, `let1`, `each`, `:=`, `->`,
  `->>`, `if*` inside the DLM channel and runs an axiom confirm/summary/log path.
- `verify_agent.sh`: adds `G-DLM-BREVITY` before the final marker;
  full suite marker -> `V0564-AGENT-ALL-PASS`.

## Evidence
- `G-DLM-BREVITY`: `DLM-BREV-DO 3`, `LET1 15`, `ASSIGN (3 7)`,
  `EACH (4 3 2)`, `THREAD 11`, `THREADLAST (4 6)`, `IFSTAR b`,
  confirm summary `axiom axiom ... admitted true`, `LOG 1`.
- Existing `G-AXIOM-DIALOG` and `G-AXIOM-REPL` outputs remain the expected
  values (full `verify_agent.sh` run recorded in `out/verify_agent_0564.txt`).
