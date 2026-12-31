# DLM v0.0864 — Maru/DLM dialogue loader streaming fix (1000/3000 pair load, no SIGSEGV)

Base `dlm_v0.0863` ledger/grammar profile untouched; reference trees untouched; **no S1/model** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/dialogue_policy.l` updated.

## Root cause and fix

- v0.0863 `:dlpload` used `u-read-file` + `u-lines`, which materialized the entire external TSV into a Lisp string/list before parsing. On a 1000-line OASST TSV file, even `:dlpload ... 1` crashed `maru-socket` with SIGSEGV (RC -11) after reading the file (~380KB); 100-line/40KB files succeeded.
- v0.0864 replaces this with **line-by-line file streaming** in `dlp-load-tsv`:
  - `file-open` / `file-read-byte` / `file-close` in `dlp-read-line`;
  - each line split on tab, symbolic frame built, appended to `*dlp-index*`, then discarded;
  - no whole-file `u-read-file`/`u-lines` allocation.

## Observed results

- External OASST TSV `/research/data_corpora/oasst1_0863/oasst_train.tsv` (9030 pairs):
  - `:dlpload ... 1000` → `dlpload 1000`, `dlpstatus learned_pairs=1000`; query `"Do you have any information about the Commodore 64?"` matched correct learned response.
  - `:dlpload ... 3000` in a fresh runtime → `dlpload 3000`, `learned_pairs=3000`; same query matched correct response.
  - Both runs survived; no SIGSEGV.
  - Nonce off-domain `"Quuxblort zibbet?"` abstains (`none|no_symbolic_match`).
- Query latency/load time: `dlpload 1000` ~45s, `3000` ~100s (CPU-only Maru interpreter); still slow but memory-stable at these scales.
- Ledger: data/dialogue_timeseries_0864.jsonl = v0863 161-record prefix + 3 loader records + summary = **165 records**.
- Gate `G-DLM-LOADER-STREAM-0864`: **15/15 PASS**; suite `V0864-AGENT-ALL-PASS`.
- Ledger SHA-256: `9f8ba34557e47fb6f127e475363f8341cf7817a33ae77d4e80b8590b3f86c35a`
- Manifest: `c32d40112c1060c3a8ec7b42d37b88e1961bccac39d5c60c7317ad46254cb157`

## Honest limits

- This fixes the whole-file loader memory/SIGSEGV failure at 1k/3k pairs. It does **not** yet test native Maru 9030 pairs; projected runtime is ~5 minutes and memory/index compactness still needs profiling.
- Loader still builds an in-memory Lisp list `*dlp-index*` with full prompt/response strings; Parquet/Arrow would avoid the TSV file-loading bottleneck but requires a reader/index design; streaming TSV fix is a prerequisite and proves the file-load crash is avoidable.
- Native Maru loader remains slower than host-side Python symbolic policy; next step is compact/indexed streaming (e.g., sparse/inverted index + row-group/chunk processing) and diagnosis of remaining VM memory characteristics.
