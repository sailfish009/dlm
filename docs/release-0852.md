# DLM v0.0852 — isolating prompt masking of DLM's bad reply in S1 correction loop

Base `dlm_v0.0851` ledger/grammar untouched; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`.

## Experiment

Same 4 real v0843 DLM failure items (`t1_clock`, `t3_book`, `t5_tomato`, `t6_math`), same candidates/verifier/axiom retention, two conditions:
- **control**: correction prompt shows full transcript including the bad DLM reply (v0851 replay);
- **masked**: correction prompt replaces bad DLM reply with `[omitted; defect confirmed: ...]`; judge question, candidates, retained axioms, verifier and retries identical.

## Observed results

| condition | correction first-attempt | accepted | total correction attempts | review first-attempt | retained axioms |
|---|---:|---:|---:|---:|---:|
| control | 0/4 | 4/4 | 9 | 4/4 | 4 |
| masked | **1/4** | 4/4 | 9 | 4/4 | 4 |

- Control replay reproduces v0851: S1 chooses original/polluted candidates first, DLM rejects with `4:20`, `missing_title_or_remember`, `ocean`, `missing_raw_or_cooked`; all recovered.
- Masked removes the verbatim bad reply and improves one item: `t6_math` becomes first-attempt correct (`43. I like tomatoes raw or cooked.`, attempts 1); other three still first-attempt wrong and rejected (`missing_term_afternoon` twice, `missing_title_or_remember`, `forbidden_term_ocean`, `missing_term_tomatoes`), then recovered via DLM verifier feedback.
- Overall first-attempt improvement 0/4 → 1/4; total attempts unchanged at 9 for 4 items; masking alone is insufficient.
- All final corrections accepted and independently revalidated 4/4 in both conditions; retained axioms 4 per condition; each guide runtime reports `reviews=4 axioms=4`.
- Ledger: data/dialogue_timeseries_0852.jsonl = v0851 52-record prefix + 8 turn records + 2 summaries = 62 records.

## Gate `G-DLM-S1-CORRECTION-MASK-0852`: 11/11 PASS

Checks ledger prefix v0851, seq strict, 8 condition turns, all final corrections accepted, independent validators pass, prompt signatures differ, two summaries, manifest/guide/snapshot hashes, no weights, base grammar unchanged. Suite `V0852-AGENT-ALL-PASS`. Ledger SHA-256 `f993f1fb97fe001775e964515f521757e658bcc999d2a0177ad533af1dba3391`; manifest `b87f325ec7f17f75ee4a471543fe116660c6e74311d6aa93bc677792a66ef1bd`.

## Interpretation

- Masking the bad DLM reply yields a small improvement (1/4 first-shot vs 0/4), specifically on the clean numeric/direct item `t6_math`.
- S1 correction selection remains weak: it still prefers evasive/partial candidates for t1/t3/t5 even without the verbatim bad reply. DLM verifier feedback remains the mechanism that guarantees final correction quality (4/4 both).
- Next step: candidate-level compacting/labeling and S1 rationale generation; masking alone does not fix S1's correction reasoning.
