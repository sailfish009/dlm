# DLM v0.0865 — native Maru 9030-pair compact streaming loader

Base `dlm_v0.0864` ledger/grammar profile untouched; reference trees untouched; **no S1/model** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/dialogue_policy.l` updated.

## Loader changes

- `dlp-hash`: rooted content tokens compressed to 64-bit-range integer hashes (mod 1e9+7).
- `dlp-frame`/`dlp-tokens`/`dlp-overlap` operate on hashed token ints; no per-entry token strings retained.
- `dlp-load-tsv` (v0864 streaming line reader) stores compact entries:
  - intent + hashed root tokens + prompt (<=160 chars) + response (<=360 chars);
  - no whole-file `u-read-file`/`u-lines`; line-by-line `file-read-byte`.

## Observed native Maru results

- External OASST TSV: `/research/data_corpora/oasst1_0863/oasst_train.tsv` (**9030 pairs**).
- `:dlpload ... 9030` → `dlpload 9030`, `learned_pairs=9030`; no SIGSEGV.
- Load time: **307.8s** (~5m08s) in Maru interpreter.
- Query first pair `"Do you have any information about the Commodore 64?"` → `matched|5|...` correct response; query time **7.42s**.
- Nonce off-domain `"Quuxblort zibbet?"` → `none|no_symbolic_match`; 0.50s.
- Gate `G-DLM-LOADER-SCALE-0865`: **12/12 PASS**; suite `V0865-AGENT-ALL-PASS`.
- Ledger: `data/dialogue_timeseries_0865.jsonl` = v0864 165-record prefix + load record + summary = **167 records**.
- Ledger SHA-256: `474c04d1f4335c4d3570d7276f65738727c19f4f8c2e753d0ba568afebf7b1c5`
- Manifest: `e1006c897b7f11b25e506446cf19554b240914ab714423e63e55c4dcc72d3d5e`
- Report: `out/loader_scale_0865_report.txt` (root: `/research/dlm_dlm_loader_scale_0865_report.txt`)
- JSON: `out/loader_scale_0865.json` (root: `/research/dlm_dlm_loader_scale_0865.json`)
- Ledger root copy: `/research/dlm_dialogue_timeseries_0865.jsonl`
- prereg: `00-prereg-0865.*`

## Interpretation and limits

- Native Maru streaming + compact hashed index resolves the whole-file SIGSEGV and loads the full 9030-pair corpus (previous 1k whole-file crash; v0864 streaming 1k/3k).
- Still slow: ~308s load, ~7.4s single query at 9030 pairs; scanning all indexed entries per query and interpreter tokenization are bottlenecks. Compact/sparse inverted index, batch querying, or Parquet/Arrow C bridge are next optimizations.
- Prompt responses are truncated to 360 chars in the compact index; full responses remain in external corpus.
