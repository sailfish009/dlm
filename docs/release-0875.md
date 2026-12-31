# DLM v0.0875 — deductive Chain-of-Thought: Horn proof trace + typed DM-IR trace + compound decomposition

Base `dlm_v0.0874`; ledger starts with v0874 226-record prefix; grammar profile 15 files unchanged; reference trees untouched; `dialogue_meaning.l`, `dm_store_0868.tsv`, `dialogue_induction.l` frozen; no S1/model answers; no `.safetensors`.

## What was tested

- Deterministic **Deductive CoT** layer over the native DLM symbolic pipeline:
  - logic: explicit Horn trace with facts, rule applications, derived atoms and conclusion; entailed proofs checked against bounded closure; not-entailed/ambiguous cases explained without pretending derivation.
  - single DM: parse (typed DM-IR) -> symbolic evidence lookup -> answer-plan/realization steps + conclusion identical to direct answer.
  - compound prompts (`", and "`): decompose into two subquestions, answer sequentially preserving context, emit per-subquestion steps + combined conclusion.
- Same 20-task benchmark across two arms (`direct` = answer only; `cot` = trace + conclusion), resetting context per task:
  - logic 6 (v0861)
  - single DM 6
  - compound DM 8 (two-part questions; direct parser sees only one intent)
- qwen4-max paired judge on 8 representative tasks (4 single + 4 compound) with same rubric (relevance, semantic_fidelity, coherence, human_likeness 1-10).

## Observed results

| arm | total / 20 | logic / 6 | single / 6 | compound / 8 | trace verified / 20 |
|---|---:|---:|---:|---:|---:|
| direct | 12/20 | 6/6 | 6/6 | **0/8** | - |
| **DCoT** | **20/20** | 6/6 | 6/6 | **8/8** | **20/20** |

- DCoT final answers preserve all single-task answers and solve all 8 compound tasks by sequential decomposition; direct arm fails compound tasks (0/8) because the symbolic parser matches one intent.
- Trace verification: logic proof atoms all in independent Horn closure; single DM trace fields match plan; compound traces contain both subanswers.

### Paired judge (8 tasks, direct vs CoT)

| arm | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|
| direct | 7.000 | 6.625 | **8.500** | **6.250** |
| CoT | **8.250** | **7.750** | 8.125 | 2.125 |

Delta CoT - direct: relevance **+1.250**, semantic_fidelity **+1.125**, coherence **-0.375**, human_likeness **-4.125**.

Gate `G-DLM-DEDUCTIVE-COT-0875`: **22/22 PASS**; ledger **231 records**; ledger SHA `73209f2d03221baab6525380002466cb80eafb8c39c55011bffeb5373ad1f5d8`; manifest `b835528e403382793402031220fb3750cfee5df50d604cf64e809f23a827192c`.

## Interpretation

- Deductive CoT is effective for **correctness/composition**: compound accuracy 0/8 -> 8/8, total 12/20 -> 20/20, with every trace step verified.
- It sharply reduces **human_likeness** (6.25 -> 2.13) and slightly lowers coherence in LLM judge ratings because verbose step-by-step symbolic output sounds machine-like. This is the mirror of inductive CoT: explicit traces help semantic fidelity but cost conversational naturalness.
- The trace is not an LLM rationalization; it is computed from Horn rules/proof provenance and typed DM-IR evidence fields, so it is faithful to the symbolic engine.

## Honest scope and limits

- Only 20 small controlled tasks (6 logic, 6 single, 8 two-part compound); compound decomposition uses a fixed `", and "` delimiter and two known subquestions, not general multi-sentence discourse parsing.
- Direct arm is intentionally the same symbolic backend without decomposition/trace; compound failure is from parser coverage, not a generic claim about non-CoT models.
- Judge rubric has noise; 8 tasks per arm, single judge pass; no fresh adaptive Turing.
- No neural CoT training; this is deterministic deductive trace/scaffolding.
- Prereg deviation: none.

## Files

- `tools/run_dcot_0875.py`
- `out/dcot_0875_report.txt`, `out/dcot_0875.json`, `out/dcot_0875_manifest.json`, `out/dcot_0875_audit.json`
- prereg: `00-prereg-0875.sh/.out/.sha256`
- root copies: `/research/dlm_dcot_0875_report.txt`, `/research/dlm_dcot_0875.json`, `/research/dlm_dialogue_timeseries_0875.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0875
./verify.sh
# G-DLM-DEDUCTIVE-COT-0875 PASS
# V0875-AGENT-ALL-PASS
```
