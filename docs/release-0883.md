# DLM v0.0883 — Vastitas corpus/status knowledge ingestion into typed event-sourced atomstore (read-only)

Base `dlm_v0.0882`; ledger starts with v0882 269-record prefix; grammar profile 15 files unchanged; reference trees untouched; Vastitas read-only; frozen DLM modules/event logs unchanged; no S1/model answers; no `.safetensors`.

## What was ingested

Read-only from `/research/Vastitas` (HEAD `edd170bd…`):
- **Doc atoms 33**: `docs/language/*.md` 21 + `docs/spec/*.md` 11 + `docs/verification.md` 1; payload path/title/lines/headings/sha256
- **Example atoms 258**: all `examples/**/*.vast`; payload category/path/lines/fn_count/has_main/use_count/content_tokens/sha256
- **StatusMention atoms 32**: occurrences of status labels in `docs/verification.md`:
  - Proved (oracle) **8**
  - Proved (bridge) **9**
  - Tested **9**
  - Planned **6**
- **Links 111**: 32 StatusMention→verification doc (`in_doc`), 79 Example→mapped language Doc (`example_of`)
- **Event log** `data/vastitas_atomstore_events_0883.jsonl`: 323 promote events, sha256 prev_hash chain, root `19e7a3fcd3571f25b74c5fffbfee529807426156d1cd9c3f76fc511b7126353d`; event log SHA `8a37e77eadb6b773ae52078ff8ab7a9a7381094f1e5e3fb046654b1c4f6be441`.
- Cert hashes: all 33 Doc + 258 Example cert hashes match source-file SHA-256; event chain valid.
- Columnar export: `out/vastitas_0883_atoms.tsv/.parquet` (323 rows), `links.tsv/.parquet` (111 rows); PyArrow filter checks: Example **258**, Doc **33**, roundtrip ok.

## Corpus index and QA

- Indexes: `by_kind`, `by_category`, `by_status`, `by_token`, `by_doc`, `outgoing`, `incoming`; exhaustive index-vs-naive validation **1809 / 1809 queries matched**.
- 12 corpus QA queries: **12 / 12 PASS**:
  language docs 21, spec docs 11, examples 258, status counts 8/9/9/6, expressions doc title `Expressions`, `book/expressions` examples 5, examples with main 172, token `affine` examples 101, verification status links 32.
- Scope note: “affine” count 101 is tokenizer-level lowercase token count (`tokenize` of example content), not case-sensitive `\bAffine\b` grep count 61; recorded explicitly.

Gate `G-DLM-VASTITAS-INGEST-0883`: **28/28 PASS**; ledger **272 records**; ledger SHA `ea7dfd25693fec2a50f08fd35e48aec3cb5727aee5e9a4b0b7a1a54d7e0b2d51`; manifest `70a08bdf4849ab243597e738ea2baf44ebd86cb67eea45e4dbcb8414ec51f898`.

## Honest scope and limits

- This is **knowledge ingestion**, not Lean/Vastitas proof verification: status labels are copied from `docs/verification.md` occurrences and provenance is recorded; DLM did not re-prove Lean theorems or typecheck `.vast` examples yet.
- Doc/status extraction is textual/section-level (not full semantic parsing of the language specification).
- Example→Doc links use category keyword mapping (79 links); unmapped categories remain unlinked.
- `format` of status atoms is occurrence-level ties to source lines; multiple occurrences on one line produce separate atoms at column positions.
- No LLM judge or adaptive Turing; deterministic ingestion/index/QA audit.
- Prereg deviation: QA expected `affine` token corrected from case-sensitive grep 61 to tokenizer-level 101; recorded in ledger/doc before final gate.

## Files

- `tools/ingest_vastitas_0883.py`
- `data/vastitas_atomstore_events_0883.jsonl`
- `out/vastitas_0883_atoms.tsv/.parquet`, `out/vastitas_0883_links.tsv/.parquet`
- `out/vastitas_ingest_0883_report.txt`, `out/vastitas_ingest_0883.json`, `out/vastitas_ingest_0883_manifest.json`, `out/vastitas_ingest_0883_audit.json`
- prereg: `00-prereg-0883.sh/.out/.sha256`
- root copies: `/research/dlm_vastitas_ingest_0883_report.txt`, `/research/dlm_vastitas_ingest_0883.json`, `/research/dlm_dialogue_timeseries_0883.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0883
./verify.sh
# G-DLM-VASTITAS-INGEST-0883 PASS
# V0883-AGENT-ALL-PASS
```
