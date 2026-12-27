# DLM v0.0855 — free symbolic Horn code translation by S1 + DLM verification

Base `dlm_v0.0854` ledger/grammar untouched; optional guide profile adds `:scodecheck`/`:scodereport`; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`.

## Experiment

Same six NL logic problems as v0854; requested output is **line-oriented symbolic Horn code**, not JSON:

```text
FACTS: fact1;fact2
RULES: rule1;rule2
QUERY: query_atom
STANCE: entailed|not_entailed|ambiguous
```

- S1 generates code with greedy decoding (max 128 tokens, max 3 attempts with DLM parser/verifier feedback).
- DLM strips think/code fences, parses labeled lines, canonicalizes facts/rules/query/stance, compares with gold logical form, and checks Horn closure semantics.

## Observed results

- **Parse-valid first attempts: 0/6**
- **Final accepted: 0/6** (all 6 items rejected across 3 attempts each)
- DLM rejection reasons included:
  - `missing_fields:facts,rules,query,stance`
  - `missing_fields:stance`, `missing_fields:rules,query,stance`
  - `facts:parse_fact_error`
- S1 outputs mostly echoed the prompt format/example, added prose, or hallucinated unrelated code fences (`csharp ... using System...`). No symbolic Horn code passed parsing and semantic verification.
- This confirms and sharpens the v0854 finding: S1's free-form translation is unreliable for strict output formats at 72.9M; JSON at least produced one parseable object in 6 items, while line-oriented symbolic code produced zero parseable translations.
- Ledger: data/dialogue_timeseries_0855.jsonl = v0854 82-record prefix + 6 turns + summary = **89 records**.
- Note: the generation run was resumed once after the 450s wall-clock tool timeout following five items; the sixth item used the same preregistered max-3-attempt protocol. Final ledgers contain 6/6 items.

## Gate `G-DLM-SYMBOLIC-CODE-0855`: 10/10 PASS

Checks ledger prefix v0854, seq strict, six symbolic-code turns, metrics recorded, accepted translations independently valid (vacuous 0 accepted), guide report present, manifest/guide hashes, no weights, base grammar unchanged. Suite `V0855-AGENT-ALL-PASS`.

- Ledger SHA-256: `17beb54d7dd86d9cca3be6d5260f4ac8c1ead6b27612303192a41f8b9e9a0bee`
- Manifest: `bd8ddb87cec6f476a85301c5789488c3fec692383627c8389bf65d4393dab5f0`
- Report: `out/symbolic_code_0855_report.txt` (root: `/research/dlm_symbolic_code_0855_report.txt`)
- JSON: `out/symbolic_code_0855.json` (root: `/research/dlm_symbolic_code_0855.json`)
- Dialogue: `out/symbolic_code_0855_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0855.jsonl`
- prereg: `00-prereg-0855.*`

## Honest interpretation

- Free symbolic code generation by S1 is currently non-viable in this setting: zero parseable outputs and zero accepted translations.
- The result is diagnostic: prompt-format adherence and code generation are the bottleneck, not DLM verification (DLM parser/verifier cleanly rejected malformed output).
- Next practical options: (a) more demonstrations/constrained decoding/grammar-constrained generation; (b) train/tune a small symbolic-code head; (c) continue with structured field selection where DLM feedback succeeds (v0854 constrained 6/6).
