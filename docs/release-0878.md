# DLM v0.0878 — KLEE-inspired guard-compatible conditional rule merging + equivalence audit

Base `dlm_v0.0877`; ledger starts with v0877 242-record prefix; grammar profile 15 files unchanged; reference trees untouched; base `dialogue_meaning.l`, `dm_store_0868.tsv`, `dialogue_induction.l`, `dialogue_realization.l`, `dialogue_staged.l` frozen; no S1/model answers; no `.safetensors`.

## What was built

- New optional native module `src/dlm/dialogue_merge.l` (added to `channel_guide.lst`):
  - `:mgreset`, `:mgenable <merged_lex|merged_grammar|merged_guards>`, `:mgstatus`, `:mganswer`
  - replaces 13 individual accepted overlay rules with **3 guarded merged blocks**:
    - `merged_lex`: 8 token rewrites (physician→doctor, enjoy/fond/taste→like, submarines→submarine, smiled→smile, laughed→laugh, mentioned→say) in one conditional table
    - `merged_grammar`: contraction negation + recall_mention + statement_when with fixed priority order
    - `merged_guards`: book_qualifier + empty_response
  - must produce payload-identical output to the unmerged 13-rule `:dianswer` path.
- Merge proposal audit:
  - `merge_lex`: accepted (8 token rules, no conflicting triggers)
  - `merge_grammar`: accepted (3 members, fixed priority)
  - `merge_guards`: accepted (2 members, fixed priority)
  - `merge_conflict_physician`: rejected with `token_conflict:physician` (physician→doctor vs physician→human); **unsound_merge_accepted=0**.
- Equivalence suites: regression 33 + holdout1 12 + holdout2 12 + blind 42 = **99 probes**; each sequence reset to fresh store/context; compare full payload and response strings between `unmerged_13` (`:dianswer`) and `merged_3` (`:mganswer`).

## Observed results

| metric | result |
|---|---:|
| accepted merge proposals | **3 / 4** |
| rejected conflict merge | **1** (`token_conflict:physician`) |
| unsound merge accepted | **0** |
| original rules → merged blocks | **13 → 3** |
| payload equivalence | **99 / 99** |
| response equivalence | **99 / 99** |
| expected correctness unmerged / merged | **95 / 95** |
| regression correctness both | **33 / 33** |
| holdout1 correctness both | **12 / 12** |
| holdout2 correctness both | 12 / 12 |
| blind correctness both | 38 / 42 |

(95/99 expected correctness reflects the 4 frozen v0.0869 blind gold wording-drift cases; merged and unmerged behavior is byte-identical on all 99 payloads.)

Gate `G-DLM-MERGE-AUDIT-0878`: **24/24 PASS**; ledger **249 records**; ledger SHA `b598dd769c70b764bd734a8f8ee6bcc6d12e90097fcd1d862ec77bd76fb6c913`; manifest `9af8c369c45de8d9e9dd1e2eab9a9bf17d864f0c5c0126e7d0235c914d38eb0a`.

## KLEE mapping

- KLEE `MergeHandler` merges branch states in a region under guard conditions (`SelectExpr(inA,av,bv)`, `Or(inA,inB)`) only when `pc`/symbolics/stack/object lifecycle are compatible (`ExecutionState.cpp:190-349`).
- DLM counterpart: merge compatible rule branches into guarded conditional blocks; conflict detection rejects two rules with the same trigger and different targets (`physician→doctor` vs `physician→human`), analogous to rejecting incompatible state merges.
- Equivalence audit ensures the merged abstraction preserves all concrete outputs of the unmerged 13-rule system on 99 tests.

## Honest scope and limits

- 99 probes cover the tested regression/holdout/blind suites; equivalence is an empirical audit, not a formal proof over all possible inputs.
- Merging is table/priority based within a hand-specified rule set; not automatic rule minimization over arbitrary theories.
- The rejected merge candidate is synthetic/controlled; real conflict detection will need type/context-sensitive guards for larger rule libraries.
- No LLM judge or adaptive Turing; deterministic payload/answer audit.
- Prereg deviation: none.

## Files

- `src/dlm/dialogue_merge.l`, `channel_guide.lst`
- `tools/run_merge_0878.py`
- `out/merge_audit_0878_report.txt`, `out/merge_audit_0878.json`, `out/merge_audit_0878_manifest.json`, `out/merge_audit_0878_audit.json`
- prereg: `00-prereg-0878.sh/.out/.sha256`
- root copies: `/research/dlm_merge_audit_0878_report.txt`, `/research/dlm_merge_audit_0878.json`, `/research/dlm_dialogue_timeseries_0878.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0878
./verify.sh
# G-DLM-MERGE-AUDIT-0878 PASS
# V0878-AGENT-ALL-PASS
```
