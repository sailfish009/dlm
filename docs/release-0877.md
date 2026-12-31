# DLM v0.0877 — KLEE-inspired Must/May/None staged validity + must/may reference resolution

Base `dlm_v0.0876`; ledger starts with v0876 239-record prefix; grammar profile 15 files unchanged; reference trees untouched; base `dialogue_meaning.l`, `dm_store_0868.tsv`, `dialogue_induction.l`, `dialogue_realization.l` frozen; no S1/model answers; no `.safetensors`.

## What was built

- New optional native module `src/dlm/dialogue_staged.l` (added to `channel_guide.lst`):
  - `:streset`, `:refclear`, `:refadd <id> <sort>`, `:reflist`, `:stagedanswer`
  - explicit referent candidate set (books) for pronoun `it` resolution:
    - >1 book referents → `STAGE=MAY`, clarify (`Which book do you mean? Could you clarify?`), no asserted answer
    - ==1 book referent → binds active book and answers
    - 0 explicit refs → defers to native active context (unique active book or clarify)
  - stage classification from frozen `di-answer` payload: `STATUS=ok` → **MUST**, `clarify` → **MAY**, `abstain` → **NONE**; payload gets `STAGE=...` field.
  - recursive `", and "` chain wrapper: stage is `NONE` if any subpart NONE, else `MAY` if any MAY, else `MUST`; response joins subanswers.
- 22-task benchmark:
  - MUST 11: single 6, independent chains 3, unique-context book pronoun 2
  - MAY 5: she/he/who ambiguity 3, missing context mention 1, two-book explicit refs 1
  - NONE 6: Jupiter, quantum-gravity book guard, missing lunch, nonce, and 2 mixed MUST+NONE chains
- Compare direct arm (answer only, no stage, no referent set) vs staged arm.

## Observed results

| arm | answer correct /22 | MUST 11 | MAY 5 | NONE 6 | stage correct | exact (stage+answer) |
|---|---:|---:|---:|---:|---:|---:|
| direct | 16/22 | 8/11 | 4/5 | 4/6 | - | - |
| **staged** | **22/22** | **11/11** | **5/5** | **6/6** | **22/22** | **22/22** |

- `unsound_must=0`, `may_asserted=0`, `none_asserted=0`.
- Two-book ambiguity case: after a book-title turn, seeding `bookA`/`bookB` refs makes direct arm assert an answer (`yes`), while staged arm returns **MAY clarify** (`Which book do you mean? Could you clarify?`) and marks exact correct.
- Missing context mention also returns MAY clarify; unsupported/OOD and missing facts return NONE abstention; mixed chains preserve covered answer + abstain and classify NONE.
- Gate `G-DLM-STAGED-MUSTMAY-0877`: **25/25 PASS**; ledger **242 records**; ledger SHA `9554d1d2ca53b809688a6bf4519ad3d3f4d0c1b11719ddbfd010c70c64c5540d`; manifest `d849fcfd9ab0caddfcc0c0a15108f24f310a3c8546f8238c92f106628b6018d8`.

## KLEE mapping

- KLEE `IncompleteSolver::PartialValidity` (`MustBeTrue/MustBeFalse/MayBeTrue/MayBeFalse/None`) + `StagedSolverImpl` exact fallback → DLM `STAGE=MUST/MAY/NONE` with MUST-only assertion and MAY clarification / NONE abstention.
- KLEE symbolic pointer resolution with `mayBeTrue`/`mustBeTrue`, candidate object list, and incomplete resolution → DLM referent candidate set over books; >1 candidate produces MAY clarify rather than silently choosing active entity.

## Honest scope and limits

- 22 small controlled tasks; two-book referents are seeded explicitly with `:refadd` (controlled memory setup similar to KLEE symbolic objects), not inferred from free-form multi-book prose.
- Stage NONE combines unsupported questions, missing facts, and mixed partial chains; no finer distinction between unsupported vs missing fact in this version.
- No LLM judge or adaptive Turing; deterministic stage/answer audit only.
- Prereg deviation: none.

## Files

- `src/dlm/dialogue_staged.l`, `channel_guide.lst`
- `tools/run_staged_0877.py`
- `out/staged_0877_report.txt`, `out/staged_0877.json`, `out/staged_0877_manifest.json`, `out/staged_0877_audit.json`
- prereg: `00-prereg-0877.sh/.out/.sha256`
- root copies: `/research/dlm_staged_0877_report.txt`, `/research/dlm_staged_0877.json`, `/research/dlm_dialogue_timeseries_0877.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0877
./verify.sh
# G-DLM-STAGED-MUSTMAY-0877 PASS
# V0877-AGENT-ALL-PASS
```
