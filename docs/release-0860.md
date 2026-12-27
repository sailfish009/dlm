# DLM v0.0860 — Vastitas-inspired typed symbolic code and proof-status audit lane

Base `dlm_v0.0859` ledger/grammar profile untouched; reference trees untouched; **no S1/model** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/symbolic_code.l` updated.

## Added mechanisms

- **Type signature registry** `*sc-sigs*` with base predicate arities/types (`cat/dog/animal/tired:1`, `met/ate/parent/ancestor:2`).
- `:sctypecheck` validates current generated facts/rules/query predicate/arity; rejects `unknown_predicate:<p>` and `arity_mismatch:<p>:want=...:got=...`.
- `:sctypeadd <pred> <arity> <sort>` registers new typed predicates; candidate applications register `bird/1 entity` and `wings/1 entity` for `has_rule`/`lex_possesses`.
- **Proof-status audit lane**:
  - `:scaudit <candidate> <check>` records checks (`base_regression`, `transfer`, `retraction`, `abstain_preserved`);
  - `:scpromote <candidate>` promotes only when all four checks are recorded; otherwise `rejected|missing_checks:...`;
  - `:screport` lists proof statuses; `:sctypes` lists type count.

## Observed results

- Base6: exact **6/6**, typecheck **6/6**.
- Typed gate test: synthetic `Every zorblax is a widget...` generated symbolic code, then `:sctypecheck` rejected `unknown_predicate:zorblax`; after `:sctypeadd zorblax 1 entity` + `widget 1 entity`, typecheck became `typecheck|ok`.
- Pre-audit promotion gate: `:scpromote has_rule` before checks returned `rejected|missing_checks:base_regression,transfer,retraction,abstain_preserved`.
- Self-expanded candidates:
  - `has_rule`, `lex_possesses`, `all_plural` each applied with target exact + typecheck ok + base6 exact/typecheck 6/6 + retraction effect + unsupported abstain;
  - all four audit checks recorded; `:scpromote` returned `verified|<candidate>` for each.
- After promotion: typed transfer exact **3/3**, typecheck **3/3**; unsupported sentence remains `ABSTAIN|unsupported_pattern`.
- Final report: `all_plural=verified|lex_possesses=verified|has_rule=verified`, `types=12`.
- Ledger: data/dialogue_timeseries_0860.jsonl = v0859 132-record prefix + 9 records + summary = **142 records**.

## Gate `G-DLM-TYPED-AUDIT-0860`: 16/16 PASS

Checks prefix v0859, seq strict, required records, base6 exact/typecheck 6/6, unknown type rejected / accepted after add, pre-audit promotion rejected, three candidates promoted verified with all audit checks, transfer-after 3/3 exact/typecheck, unsupported abstain, S1/model false, manifest/module/guide hashes, no weights, grammar profile unchanged. Suite `V0860-AGENT-ALL-PASS`.

- Ledger SHA-256: `1c04a074ecc15cf495a3f25fad16221a4d73bb98941f50ce7162e50951ef11f4`
- Manifest: `ad24df193c183b2294ce6bae5e4bb3968c80514f70726c60cb2f2f65aab4ae7c`
- Report: `out/typed_audit_0860_report.txt` (root: `/research/dlm_dlm_typed_audit_0860_report.txt`)
- JSON: `out/typed_audit_0860.json` (root: `/research/dlm_dlm_typed_audit_0860.json`)
- Dialogue: `out/typed_audit_0860_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0860.jsonl`
- prereg: `00-prereg-0860.*`

## Honest limits

- Typed signatures check predicate arity/type labels and local syntax; they are not Lean-level dependent types and do not prove semantic correctness of natural-language translation.
- Audit checks are host-run regression/transfer/retraction/abstention evidence recorded in DLM proof-status; promotion is conditional on recorded checks, not a mechanized proof of axiom soundness.
- Candidate type registration for `has_rule`/`lex_possesses` is tied to the controlled benchmark registry (`bird`, `wings`); arbitrary predicates require explicit `:sctypeadd`.
