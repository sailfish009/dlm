# DLM v0.0858 — DLM-only self-expanding grammar/lexicon loop from abstain log

Base `dlm_v0.0857` ledger/grammar profile untouched; reference trees untouched; **S1/model not used** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/symbolic_code.l` updated.

## DLM self-expansion mechanism

- `:symcode` records every `ABSTAIN|...` dialogue in `*sc-abstain-log*`.
- `:scpropose` analyzes abstain-log token cues and proposes candidate extensions without external model:
  - `has_rule` from `every ... has ...` / `does ... have ...`;
  - `lex_possesses` from `possesses` / `possess` cues;
  - `all_plural` from `all ... are ...` cues.
- `:scapply <candidate>` applies the extension; `:scaccept`/`:screject` record verdicts; `:sclog`/`:scaccepted` inspect state.
- Host DLM verifier protocol:
  1. base6 regression exact before expansion;
  2. feed unseen examples + unsupported sentence; all abstain and enter log;
  3. DLM proposes candidates;
  4. apply each candidate; verify target unseen exact + base6 regression 6/6 + previously accepted targets; accept only if all pass;
  5. unsupported sentence must remain abstain.

## Observed results

- Baseline base6 exact: **6/6**.
- Abstain log observations: **4/4** (`has`, `possesses`, `all_plural`, unsupported), all `ABSTAIN|unsupported_pattern`.
- DLM proposals: **`['has_rule', 'lex_possesses', 'all_plural']`** (no proposal for unsupported sentence).
- Candidate verification/accepted:
  - `has_rule`: target exact, base6 6/6 → accepted
  - `lex_possesses`: target exact, base6 6/6, previous accepted target ok → accepted
  - `all_plural`: target exact, base6 6/6, previous accepted targets ok → accepted
- Unsupported sentence after all expansions: remains **`ABSTAIN|unsupported_pattern`**.
- Summary: accepted 3/3; rejected 0; `s1_used=false`, `model_loaded=false`.
- Ledger: data/dialogue_timeseries_0858.jsonl = v0857 112-record prefix + 10 turns + summary = **123 records**.

## Gate `G-DLM-SELF-EXPANSION-0858`: 13/13 PASS

Checks ledger prefix v0857, seq strict, baseline 6/6, four abstain observations, expected proposals, three candidates accepted with clean base6 regression, unsupported remains abstain, S1/model not used, manifest/module/guide hashes, no weights, grammar profile unchanged. Suite `V0858-AGENT-ALL-PASS`.

- Ledger SHA-256: `b17bf787c6cbace6f6e4e6d18d72ccf019bcc56e43a2fc5c514f6f18888ed549`
- Manifest: `c765d48cdb885e8c323aae91a1d9181b8f5f8eb720abad42cf09812687002719`
- Report: `out/dlm_self_expansion_0858_report.txt` (root: `/research/dlm_dlm_self_expansion_0858_report.txt`)
- JSON: `out/dlm_self_expansion_0858.json` (root: `/research/dlm_dlm_self_expansion_0858.json`)
- Dialogue: `out/dlm_self_expansion_0858_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0858.jsonl`
- prereg: `00-prereg-0858.*`

## Honest limits

- Candidate hypothesis space is small/explicit (`has_rule`, `lex_possesses`, `all_plural` derived from abstain cues and known candidate registry), not arbitrary grammar induction.
- Lexicon mapping for `possesses/possess` is a candidate generated from abstain tokens; verification checks generated symbolic code against target/expected patterns and base6 regression, not full natural-language semantics.
- Unsupported sentences remain abstain conservatively; no open-domain NLU/full FOL.
