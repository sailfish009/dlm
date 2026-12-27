# DLM v0.0857 — DLM-only symbolic code generation with grammar/lexicon expansion and abstention

Base `dlm_v0.0856` ledger/grammar profile untouched; reference trees untouched; **S1/model not used** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/symbolic_code.l` updated.

## DLM-only changes

- Explicit abstention: unsupported sentence -> `ABSTAIN|unsupported_pattern`; no query -> `ABSTAIN|no_query`; never guesses code.
- Optional grammar templates (disabled by default):
  - `has_rule`: `Every X has Y` -> `Y(?x) :- X(?x)`; `Does X have Y` -> `Y(X)`;
  - `all_plural`: `All Xs are Ys` -> singularized `Y(?x) :- X(?x)`.
- Lexicon expansion command `:sclexadd <surface> <canonical>` maps unseen verb forms (e.g., `possesses -> has`, `possess -> have`).
- Control commands `:scenable <template>`, `:screset`, `:scstatus`; DLM runtime handles all translation without S1 inference.

## Observed results

- Base 6 benchmark dialogues: exact symbolic code **6/6**.
- Unseen concept phrase `Every bird is an animal. Tweety is a bird. Is Tweety an animal?`: exact **without expansion** (generic pattern generalization).
- Unseen `has` phrase:
  - before expansion: `ABSTAIN|unsupported_pattern`
  - after `:scenable has_rule`: exact code (`wings(?x) :- bird(?x)`, `wings(tweety)`)
- Unseen `possesses/possess` phrase:
  - before expansion: `ABSTAIN|unsupported_pattern`
  - after `:scenable has_rule` + `:sclexadd possesses has` + `:sclexadd possess have`: exact code
- Unseen `All dogs are animals...`:
  - before expansion: `ABSTAIN|unsupported_pattern`
  - after `:scenable all_plural`: exact code (`animal(?x) :- dog(?x)`, `animal(rex)`)
- Unsupported sentence `The cat sat on the mat.`: `ABSTAIN|unsupported_pattern`
- After `:screset`, expanded `has` phrase abstains again (`unsupported_pattern`), confirming extension state resets.
- Ledger: data/dialogue_timeseries_0857.jsonl = v0856 96-record prefix + 15 turn records + summary = **112 records**.

## Gate `G-DLM-GRAMMAR-ABSTAIN-0857`: 18/18 PASS

Checks ledger prefix v0856, seq strict, all cases recorded, base6 exact 6/6, unseen generic exact, 5 abstain cases with `unsupported_pattern`, 3 post-expansion exact, `s1_used=false`/`model_loaded=false`, manifest/module/guide hashes, no weights, grammar profile unchanged. Suite `V0857-AGENT-ALL-PASS`.

- Ledger SHA-256: `fac9e8d5149622eaf0545a5470a0f208df5436dbc2c88d376820b190b94db93b`
- Manifest: `4ee180b50c04cadc79db7557647956037cd381f3318bed12faaf9dd07c629ecf`
- Report: `out/dlm_grammar_abstain_0857_report.txt` (root: `/research/dlm_dlm_grammar_abstain_0857_report.txt`)
- JSON: `out/dlm_grammar_abstain_0857.json` (root: `/research/dlm_dlm_grammar_abstain_0857.json`)
- Dialogue: `out/dlm_grammar_abstain_0857_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0857.jsonl`
- prereg: `00-prereg-0857.*`

## Honest limits

- Expansion is explicit grammar/lexicon configuration, not autonomous discovery of new grammar rules; it demonstrates DLM can extend controlled coverage without S1 or neural inference.
- Abstention is conservative: any sentence outside enabled templates yields `unsupported_pattern`; the system does not attempt open-domain NLU, full FOL, or semantic parsing beyond controlled patterns.
- Templates handle limited English forms (`Every X is a Y`, `Every X has Y`, `All Xs are Ys`, simple past SVO, etc.); quantifier scope, relative clauses, and arbitrary natural language remain out of scope.
