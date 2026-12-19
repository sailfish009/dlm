# dlm 0.0568 — deductive language-rule filling in the Maru/DLM REPL

Base: dlm_v0.0567 (Maru v0.0006). Pre-registration: `00-prereg-0568.sh`
(`docs/prereg-0568-deductive-lang-fill.sha256`), fixed before gate runs.

## Motivation
The mechanical parser/generator (`os-term`, `os-nt`, `web-say-atom`) is exact
for covered frames and intentionally abstains/fails elsewhere. This experiment
fills those gaps with deductive structure inside the Maru/DLM REPL: hypothesis
generalization from multiple positive examples, negative constraints, and
rule/positive retraction on counterexamples.

## Added
- `src/dlm/lang_deduce.l`:
  - patterns with placeholders, literals, optional literals `(opt "tok")`, and
    alternatives `(alt "a" "b")`, content-keyed by FNV-1a;
  - `:dlmode 0|1`, `:dlpos PRED A1 A2 SENTENCE...`, `:dlneg SENTENCE...`,
    `:dlparse SENTENCE...`, `:dlsay PRED A1 A2`, `:dlstatus`;
  - least-general generalization (`ld-lgg`) of token skeletons: optional
    inserted tokens and alternative literal tokens;
  - rule admission requires all observed positives parse/generate-roundtrip
    and all negative sentences are rejected; a negative matching a rule
    retracts the rule and matching positive observation (`pv-dl-revisions`);
  - state persists through `:save/:load` with agent hook lists generalized to
    iterate all save/reset hooks.
- `src/agent/lang_deduce_run.l` + `tools/run_ded_lang_bench.py`: real REPL
  stdin driver and four-arm scorer.
- `verify_agent.sh`: `G-DED-LANG`; final marker `V0568-AGENT-ALL-PASS`.

## Recorded results
- Mechanical baseline: 2/8 held-out checks.
- One-shot literal replacement (`:dlmode 0`): 5/8.
- Deductive arm (`:dlmode 1`): **8/8** held-out checks:
  - depend: parse canonical + optional "really", generate canonical, reject
    "depends in";
  - madeof: parse "of" + "from" alternation, generate canonical "of", reject
    "made with".
- Counterexample revision: noisy `:dlpos ... depends in bob` learned then
  `:dlneg alice depends in bob` emitted `LANGDL-RETRACT`, removed rule and
  positive; final status `(dlstatus rules 2 pos 4 neg 3 rev 1 mode 1)`.
- Persistence: fresh process `:load out/ded_lang_state.l` -> held-out 8/8.
- `G-DED-LANG PASS`; full `bash verify_agent.sh` -> `V0568-AGENT-ALL-PASS`
  (`out/verify_agent_0568.txt`).

## Honest limits
- The fixture has two constructions and 8 held-out checks; it is a
  deterministic integration gate, not a statistical generalization claim.
- Negatives are supplied as REPL dialogue lines; autonomous hypothesis-space
  search over much larger grammar spaces remains future work.
- Mechanical fallback still produces its own (possibly wrong) atoms on
  rejected negatives (e.g. `chair is made with metal` -> mechanical `made:chair`);
  the gate checks that the learned `madeof` rule rejects the negative, not
  that the mechanical layer abstains.
