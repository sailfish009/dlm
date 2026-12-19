# dlm 0.0562 — multi-party axiom dialogue (web / LLM / human / DLM)

Tree from dlm_v0.0561. Added `src/agent/axiom_dialog.l` (+ channel load,
`src/agent/test_axiom_dialog.l`, gate `G-AXIOM-DIALOG` in `verify_agent.sh`).

## Axiom dialogue model
- Global transcript `pv-ax-log` of turns `(turn speaker kind payload)`;
  speakers: `web`, `llm`, `human`, `dlm`.
- Candidate entries `pv-axioms` keyed by canonical rule schema
  (`bc-schema-key`, alpha-canonical); entry fields:
  `(key rule class status web llm human reject)`.
- Classes/status:
  - `hypothesis/open`: LLM proposal;
  - `empirical/supported`: web evidence + kernel non-vacuous/consistent;
  - `axiom/axiom`: human confirmation + kernel-consistent, admitted via
    `admit-rule` and basis-cell verdict;
  - `rejected`: kernel reject (vacuous/counterexample) or human deny/
    counterexample; basis-cell negative verdict.
- Moves: `ax-llm-propose`, `ax-web-support` (records source), `ax-human-confirm`
  (human normative definition + kernel test/admit), `ax-human-deny`,
  `ax-human-counterexample`, `ax-dlm-verdict`, `ax-query-distinguish`
  (DLM asks a witness atom distinguishing two candidate axioms),
  `ax-refresh` (re-test after facts/retraction), `ax-summary`, `ax-reset!`.
- Retraction integration: after `:retract`, `ax-refresh` re-runs kernel test;
  vacuous/rejected rules are retracted from admitted rules, basis-cell stale
  sync fires, and class/status become `rejected/stale-or-reject`.

## G-AXIOM-DIALOG outcomes
Setup: parent a b, parent b c; rwrong = grandparent(x,y):-parent(x,y);
rgood = grandparent(x,z):-parent(x,y),parent(y,z).
- LLM proposes rwrong -> `hypothesis open` (not admitted).
- Web supports rgood with source -> `empirical supported` (kernel ok, new 1).
- DLM witness query rgood vs rwrong -> witness `(atom grandparent (a c))`.
- Human denies rwrong -> `rejected human-deny`, not admitted.
- Human confirms rgood -> `axiom axiom`, `accept 1`, admitted.
- Basis-cell route `((3277428280 131072))`; `holds grandparent(a,c)` true.
- `:retract b c` -> `ax-refresh rgood` -> `rejected stale-or-reject`
  (kernel vacuous), admitted rule removed, holds false.
- Dialogue log: 5 turns preserved (ax1..ax5).

`bash verify_agent.sh` -> `V0562-AGENT-ALL-PASS` (G-AXIOM-DIALOG added).
