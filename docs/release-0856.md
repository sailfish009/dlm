# DLM v0.0856 — DLM-primary NL → symbolic Horn code generation with S1 stance assistance

Base `dlm_v0.0855` ledger/grammar profile untouched; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`. Grammar profile 15 files unchanged; optional guide profile adds `src/dlm/symbolic_code.l` (loaded after `grammar_dialogue.l` in `channel_guide.lst`).

## DLM primary generator

`src/dlm/symbolic_code.l` implements rule/token-pattern translation from controlled natural-language dialogue into symbolic Horn code fields:
- `FACTS`, `RULES`, `QUERY`, `STANCE: pending`, optional `AMBIGUITY`
- handles every/all concept rules, relational parent/ancestor recursive template, `X is a/an Y`, `X is a parent of Y` clauses, past `ate(time,object)`, `met(X,Y)`, pronoun ambiguity marker (`she`), yes/no and wh questions.
- DLM runtime command `:symcode <dialogue>` generates code itself; S1 assists only by selecting stance/disambiguation (`entailed`/`not_entailed`/`ambiguous`), and DLM kernel verifier checks the selected stance against generated facts/rules/query/Horn closure.

## Observed results

- **DLM generation exact vs gold: 6/6** for facts/rules/query (canonical logical form).
- **S1 stance first-attempt correct: 1/6** (`pronoun_ambiguous` only; S1 often chose `ambiguous` when no slot or `not_entailed` when query was derivable).
- DLM verifier rejections: `no_unresolved_slot`, `counterexample_query_derivable`; S1 retried remaining stance options.
- After DLM feedback: all 6 stances accepted; independently validated **6/6**; retained symbolic codes 6; guide report `symbolic_code_accepted=6`.
- Ledger: data/dialogue_timeseries_0856.jsonl = v0855 89-record prefix + 6 turns + summary = **96 records**.

## Gate `G-DLM-CODE-GEN-0856`: 11/11 PASS

Checks: ledger prefix v0855; seq strict; 6 turns; DLM generation exact 6/6; all final stances accepted/independently valid; guide report `symbolic_code_accepted=6`; manifest/guide/module hashes; no weights; grammar profile unchanged. Suite `V0856-AGENT-ALL-PASS`.

- Ledger SHA-256: `72a3aa3d161a23b314a2cafbea8723445f338fc6ef86f722ca73d7fa5d4fdfad`
- Manifest: `c55c856752abba069aed00b50e5716e102ab48b62092962ecca24659932d502d`
- Report: `out/dlm_symbolic_code_0856_report.txt` (root: `/research/dlm_dlm_symbolic_code_0856_report.txt`)
- JSON: `out/dlm_symbolic_code_0856.json` (root: `/research/dlm_dlm_symbolic_code_0856.json`)
- Dialogue: `out/dlm_symbolic_code_0856_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0856.jsonl`
- prereg: `00-prereg-0856.*`

## Honest limits

- DLM translation is **pattern/grammar-based over the controlled benchmark fragment**, not open-domain natural-language understanding; unseen sentence forms require new grammar/lexicon rules or abstain.
- S1's stance assistance is weak first-shot (1/6); DLM's Horn-kernel counterexample feedback is what recovers final stance correctness.
- The generated code is line-oriented Horn symbolic code with `?x/?y/?z` variables; it does not cover full FOL/quantifier scope, general pronoun resolution, or arbitrary symbolic-program synthesis.
- DLM runtime remains `maru_v0.0034`; the separate `maru_v0.0035/0036` PEQC prototype is not linked to this translation path.
