# DLM v0.0881 — hot-index-driven dependency slicing + cached plans with epoch/negative-evidence invalidation

Base `dlm_v0.0880`; ledger starts with v0880 259-record prefix; grammar profile 15 files unchanged; reference trees untouched; v0.0879/0880 event log, modules, and index script frozen; no S1/model answers; no `.safetensors`.

## What was built

- Token/alias retrieval planner over `AtomStoreIndex` (v0.0880):
  - automatic `by_token` index from atom payload symbols (fact keys/values, rule from/to/name/rule_id, atom ids)
  - controlled aliases for implicit typed links (physician/doctor→role+rule, book facts, submarines, taste/fond/enjoy/tea/jazz, emotion facts)
  - grammar/guard triggers (contraction negation, statement_when, recall_mention/mentioned, guard_book_qualifier, guard_empty_response)
  - `plan(prompt, epoch)` returns active Fact/Rule atoms filtered by epoch active status.
- Slicing parity:
  - epoch0: 10 prompts (physician, book_anglerfish, book_submarine, human, breakfast, smile, jazz, tea, quantum, jupiter)
  - epoch2: 4 retraction-sensitive prompts (physician, book_anglerfish, book_submarine, breakfast)
  - compare full atomstore load vs slice load in DLM; exact `STATUS/FOCUS/VALUE/EVIDENCE/RESPONSE` equality.
- Plan cache:
  - `PlanCache` keyed by `(prompt, epoch, active-context-hash)`
  - epoch0: 10 prompts × 100 requests = 1000 requests
  - epoch1/2/3: 30 requests to verify invalidation
  - stale-atom check on every cached plan; positive retraction and negative-cache restore checks.

## Observed results

### Dependency slicing + DLM parity
| metric | value |
|---|---:|
| parity matched / total | **14 / 14** |
| epoch0 parity / total | 10 / 10 |
| epoch2 parity / total | 4 / 4 |
| full active facts / rules (epoch0) | 15 / 13 |
| avg slice facts / rules (epoch0) | **2.3 / 2.0** |
| total slice facts / rules over 10 prompts | 23 / 20 |

- Slice loading uses far fewer atoms while DLM responses are identical to full atomstore loading.
- Slice sizes still include conservative book/guard atoms for book queries; further precision requires type/context-aware slicing.

### Plan cache
| metric | value |
|---|---:|
| epoch0 requests | 1000 |
| epoch0 hits / misses | **990 / 10** |
| cached_equal / requests | **1000 / 1000** |
| epoch transition misses | 30 |
| epoch transition equal | 30 / 30 |
| distinct context hashes | 4 |
| stale cache entries | **0** |
| positive retraction invalidation | **True** (physician rule removed epoch0→1) |
| negative cache / restore invalidation | **True** (anglerfish fact absent epoch2, restored epoch3) |
| cached lookup ms vs fresh plan ms | **0.577 vs 8.171 ms** (~14×) |

Gate `G-DLM-SLICING-CACHE-0881`: **29/29 PASS**; ledger **262 records**; ledger SHA `de23114e8a36351c64ea401cd1d9931d2af5790f0d7a074ed396edf434ad1244`; manifest `4eeb5f2e7c6a7f408d10aaf4e1c2028c8e0ef872e5b5f2a12769e11a6ed88838`.

## Honest scope and limits

- Retrieval planner aliases/feature triggers are hand-specified for the small controlled atomstore; automatic semantic retrieval/type-aware slicing is future work.
- Real atomstore is still small (35 atoms); slicing parity is exhaustive on the listed 14 prompts, not a formal proof over all prompts.
- Cache timing is single-run Python wall-clock (0.577 vs 8.171 ms over 1000 requests); the hit/miss/equality/invalidation evidence is deterministic, timing is noise-sensitive.
- Cache and planner are host-side; Maru still receives TSV/overlay commands via host.
- No LLM judge or adaptive Turing; deterministic slicing/cache/DLM parity audit.
- Prereg deviation: none.

## Files

- `tools/run_slicing_cache_0881.py`
- `out/slicing_cache_0881_report.txt`, `out/slicing_cache_0881.json`, `out/slicing_cache_0881_manifest.json`, `out/slicing_cache_0881_audit.json`
- prereg: `00-prereg-0881.sh/.out/.sha256`
- root copies: `/research/dlm_slicing_cache_0881_report.txt`, `/research/dlm_slicing_cache_0881.json`, `/research/dlm_dialogue_timeseries_0881.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0881
./verify.sh
# G-DLM-SLICING-CACHE-0881 PASS
# V0881-AGENT-ALL-PASS
```
