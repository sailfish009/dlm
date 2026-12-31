# DLM v0.0873 — realization/abstention style ablation on identical semantic plans (frozen v0.0872 script, 13-rule overlay)

Base `dlm_v0.0872`; ledger starts with v0872 217-record prefix; grammar profile 15 files unchanged; reference trees untouched; `src/dlm/dialogue_meaning.l`, `data/dm_store_0868.tsv`, `src/dlm/dialogue_induction.l`, and `data/open_script_0872.json` frozen unchanged; no S1/model answers; no `.safetensors`.

## Intervention

- New optional native module `src/dlm/dialogue_realization.l` (added to `channel_guide.lst`):
  - `:drset <style>`, `:drreset`, `:drstatus`, `:dranswer`
  - styles only rewrite `RESPONSE` on `STATUS=abstain` payloads; semantic plan fields (`STATUS/FOCUS/VALUE/EVIDENCE/QTYPE/PRED/ACT`) stay identical.
  - styles: `verbose` (frozen wording), `natural` (fixed natural abstain/qualifier/missing wording), `concise` (short direct wording), `rotating` (cycle 3 natural variants).
- Same fixed 12-turn v0.0872 open-domain script across 4 arms; same 13 cumulative overlay rules; state reset per arm.
- Gate confirms semantic plan fields are identical across all styles for every turn.
- Judge every turn in every arm with qwen4-max (relevance, semantic_fidelity, coherence, human_likeness); 12/12 judged per arm.

## Observed results

| arm | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|
| `verbose` | **5.917** | **5.917** | **6.583** | 2.833 |
| `natural` | 5.000 | 4.917 | 5.917 | 2.833 |
| `concise` | 4.750 | 4.750 | 5.500 | 2.833 |
| `rotating` | 5.667 | 5.750 | 6.333 | **3.250** |

Paired deltas:
- `rotating - verbose`: relevance -0.250, semantic_fidelity -0.167, coherence -0.250, human_likeness **+0.417**
- `natural - verbose`: relevance -0.917, semantic_fidelity -1.000, coherence -0.666, human_likeness 0.000
- `concise - verbose`: relevance -1.167, semantic_fidelity -1.167, coherence -1.083, human_likeness 0.000
- `rotating - natural`: relevance +0.667, semantic_fidelity +0.833, coherence +0.416, human_likeness +0.417
- `rotating - concise`: relevance +0.917, semantic_fidelity +1.000, coherence +0.833, human_likeness +0.417

Gate `G-DLM-REALIZATION-0873`: **17/17 PASS**; ledger **223 records**; ledger SHA `5a73c023925349f677692f421cffaa1df85d2a794519a3fcc1577f48d16544f1`; manifest `e10c82dc117fa9f0e46b9cf27cb829246e592f3bc50d3d1c0135b35bfcd3e0c4`.

## Interpretation and limits

- Rotating honest abstention variants modestly improve human_likeness (+0.417) over repeated frozen wording while keeping semantics fixed; natural/concise did not improve human_likeness, and judge relevance/semantic scores fluctuate because judge sees different wording.
- Absolute human_likeness remains low (~2.8-3.25) because this open-domain script still contains many out-of-coverage turns; wording style cannot compensate for missing semantic coverage or mediocre fallback.
- Same script as v0.0872 is reused for a controlled style-only intervention; risk of judge/script overfit is acknowledged; no fresh adaptive Turing in this version.
- Judge rubric noise and occasional tolerant parse retry; no claim of human Turing pass.
- Prereg deviation: none.

## Files

- `src/dlm/dialogue_realization.l`, `channel_guide.lst`
- `tools/run_realization_0873.py`
- `out/realization_0873_report.txt`, `out/realization_0873.json`, `out/realization_0873_manifest.json`, `out/realization_0873_audit.json`
- prereg: `00-prereg-0873.sh/.out/.sha256`
- root copies: `/research/dlm_realization_0873_report.txt`, `/research/dlm_realization_0873.json`, `/research/dlm_dialogue_timeseries_0873.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0873
./verify.sh
# G-DLM-REALIZATION-0873 PASS
# V0873-AGENT-ALL-PASS
```
