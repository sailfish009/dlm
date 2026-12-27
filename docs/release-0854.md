# DLM v0.0854 — S1 natural-language → symbolic logic translation with DLM verification

Base `dlm_v0.0853` ledger/grammar untouched; optional guide profile adds `:nlcheck`/`:nlreport`; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`.

## Experiment

Six natural-language logic problems with gold strict JSON:
`facts`, `rules` (Horn, `?x` vars), `query`, `stance` (`entailed`/`not_entailed`/`ambiguous`).

Two translation arms:
1. **free generation** — S1 generates single-line JSON with greedy generation (max 96 tokens); DLM extracts JSON, checks schema, canonical logical form over facts/rules/query/stance, and Horn closure semantics; malformed/mismatched output returns error and one retry.
2. **constrained field decoding** — S1 selects each field (`facts`, `rules`, `query`, `stance`) from candidate values by token log-likelihood; DLM validates assembled JSON; on mismatch removes chosen option for that field and retries until accepted (max 8 attempts); accepted translations retained.

## Observed results

### Free generation: 0/6 accepted

- Parse-valid first attempt: **1/6** (`dogs_absent`; JSON object lacked required `rules`/`facts` keys).
- Final accepted: **0/6** after 2 attempts each.
- DLM parser/verifier rejections: `parse_error:no_json_object`, `json_error:Illegal trailing comma`, `missing_key:rules`, `missing_key:facts`.
- Free-form S1 generation is not reliable enough for strict symbolic code; DLM rejects malformed translations rather than accepting them.

### Constrained field decoding: 6/6 final accepted

- First-attempt fully correct: **0/6** — S1 often initially chose wrong facts/rules/stance under token likelihood.
- DLM field-level feedback (`facts_mismatch`, `rules_mismatch`, `query_mismatch`, `stance_mismatch`) removed the chosen mismatched option and retried.
- Attempts: cats 5, dogs 7, pronoun 2, time 2, ancestor 2, closed_world 6; all final translations exact canonical JSON and independently revalidated **6/6** by DLM Horn closure/canonical-form checker.
- No unsound accepted translations (`no_unsound_accepted=true`); guide report `constrained_accepted=6 free_accepted=0`.
- Ledger: data/dialogue_timeseries_0854.jsonl = v0853 69-record prefix + 12 translation records + summary = 82 records.

## Gate `G-DLM-NL-TRANSLATION-0854`: 12/12 PASS

Checks: prefix v0853; seq strict; 12 translation turns; constrained all accepted/independently valid; free metrics recorded; guide report `constrained_accepted=6`; no unsound accepted; manifest/guide hashes; no weights; base grammar unchanged. Suite `V0854-AGENT-ALL-PASS`.

- Ledger SHA-256: `0be9ad4300c1ff086f3b058a416e21ee0e8ac5c13558245af9bec6c1a5640cf5`
- Manifest: `8d054a3afa35c36166e8093c2222a6faed6c8dc3b926c0f24936b978cd0454c1`
- Report: `out/nl_translation_0854_report.txt` (root: `/research/dlm_nl_translation_0854_report.txt`)
- JSON: `out/nl_translation_0854.json` (root: `/research/dlm_nl_translation_0854.json`)
- Dialogue: `out/nl_translation_0854_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0854.jsonl`
- prereg: `00-prereg-0854.*`

## Honest limits

- Free-form translation failed in this small pilot; constrained field decoding succeeds only because candidate options contain the gold values and DLM gives field-specific mismatch feedback. This is **structured translation selection**, not open-ended code generation.
- The fragment is bounded Horn/Datalog with strict canonical facts/rules/query/stance; natural-language fidelity is checked against gold formal specs, not proved from raw language semantics. Quantifier scope/pronoun/time ambiguity is represented only by the explicit `ambiguous` stance for flagged items.
- DLM runtime is still `maru_v0.0034`; the separate `maru_v0.0035/0036` PEQC prototype is not linked to this dialogue translation path.
