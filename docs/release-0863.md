# DLM v0.0863 — web dialogue corpus scale-up and symbolic policy scaling curve

Base `dlm_v0.0862` ledger/grammar profile untouched; reference trees untouched; **no S1/model** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged.

## Corpus scale-up

- Source: `OpenAssistant/oasst1` ready messages (Apache-2.0), English prompter→assistant pairs.
- Selection: non-deleted, prompt 5..600 chars, response 10..3000 chars, dedup normalized prompt, sorted by message_id; **9,080 qualifying pairs**; last 50 held-out test; external train TSV **9,030 pairs**.
- External corpus stored outside DLM tree at `/research/data_corpora/oasst1_0863/` (34MB gz, 8.8MB TSV, LICENSE); manifest `data/web_dialogue_scale_0863_manifest.json` records URLs, Apache-2.0, SHA-256.
- Existing cached Taxi Language web dialogues parse to **191 pair-level dialogues** (previous v0.0862 `:dlp` index had 245 records including 54 QA duplicates).

## Symbolic policy scaling curve

Same symbolic frame policy algorithm (intent + rooted content-token overlap) evaluated on fixed 50 held-out OASST prompts; exact normalized retrieval baseline 0/50 at every scale. Token-F1 is a lexical-overlap proxy against reference responses.

| scale | train pairs | matched/50 | match rate | mean token F1 | matched F1 | Taxi paraphrase 8-probe | build/query s |
|---|---:|---:|---:|---:|---:|---:|---:|
| taxi_191 | 191 | 24 | 0.48 | 0.0182 | 0.0379 | **8/8** | 0.002 / 0.003 |
| oasst_1000 | 1,000 | 48 | 0.96 | 0.1474 | 0.1536 | 0/8 | 0.012 / 0.014 |
| oasst_3000 | 3,000 | 49 | 0.98 | 0.1594 | 0.1626 | 0/8 | 0.038 / 0.032 |
| oasst_6000 | 6,000 | 49 | 0.98 | 0.1726 | 0.1762 | 0/8 | 0.074 / 0.058 |
| oasst_9030 | 9,030 | 50 | 1.00 | 0.1751 | 0.1751 | 0/8 | 0.111 / 0.091 |

- Held-out match coverage rises 0.48→0.96→0.98→0.98→1.00; mean token-F1 rises 0.018→0.147→0.159→0.173→0.175 with diminishing returns after 3k–6k in this 9k corpus.
- Taxi paraphrase probes collapse from 8/8 on the Taxi-only index to 0/8 when only OASST pairs are indexed: the symbolic policy has no domain-switch/priority/confidence mechanism; larger unrelated corpus can crowd out in-domain policy matches. This is a real scale-up failure mode, not a parser bug.
- Nonce off-domain prompt `"Quuxblort zibbet?"` at max scale: unmatched/abstain (matched=false, score=0).
- Gate `G-DLM-DIALOGUE-SCALE-0863`: **14/14 PASS**; suite `V0863-AGENT-ALL-PASS`.
- Ledger: data/dialogue_timeseries_0863.jsonl = v0862 153-record prefix + 7 records + summary = **161 records**.
- Ledger SHA-256: `5c8f04dc7071254cd9087102aa3d85586d2a27eb7e8f0d889e9b409e305bbe4b`
- Manifest: `f5fcf2c9bdcb6948b3c14cc3c2cf2c9af2d7c905a8babe10069200e50e670f1c`
- Report: `out/dialogue_scale_0863_report.txt` (root: `/research/dlm_dlm_dialogue_scale_0863_report.txt`)
- JSON: `out/dialogue_scale_0863.json` (root: `/research/dlm_dlm_dialogue_scale_0863.json`)
- Ledger root copy: `/research/dlm_dialogue_timeseries_0863.jsonl`
- prereg: `00-prereg-0863.sh/.out/.sha256`

## Native Maru loader limit observed

- `src/dlm/dialogue_policy.l` native `:dlpload` was tested on external TSV: 100 pairs loaded successfully; 1,000 pairs caused the `maru-socket` runtime to exit with SIGSEGV (`RC -11`) before command output. The scaling-curve tool therefore uses a host-side CPU symbolic policy implementing the same frame algorithm; native Maru scaling remains an open runtime/memory issue to fix before claiming native 10k-pair learning.

## Honest limits

- 9,030 pairs is still tiny vs LLM corpora (order 10⁻⁶ % of 10¹² tokens), and token-F1 is a lexical proxy; no LLM/human judge evaluation of OASST answers at scale was run in this version.
- Symbolic policy returns a nearest stored web response; no response synthesis, no multi-turn context/persona state, no domain-priority or confidence threshold beyond "same intent + overlap>0".
- Taxi paraphrase collapse under OASST-only indexing shows that scaling requires domain routing/priority/mixed-index confidence; naive index growth is not monotonically beneficial.
