# dlm_v0.0896 — web-fetched Turing-test data → native DLM learning → fresh adaptive blind Turing test

## Scope
- Base: `dlm_v0.0895` frozen; native addition `src/dlm/web_learn_router.l` loaded last in `channel_guide.lst`: `wl-talk` tries DM/proof-experience route; on unsupported/empty abstain consults native `dialogue_policy` `:dlpask` index learned from web pairs; matched response returns `rtalk STATUS=ok|FOCUS=web_learned|EVIDENCE=web:dlp`; otherwise hybrid `nc-talk` fallback; `:rtalk` overridden to `wl-talk`.
- Shell fetch/harness `tools/fetch_web_turing_0896.sh`, `tools/web_turing_0896.sh` (bash/coproc/curl/jq, no Python). Gate `G-DLM-WEB-LEARN-TURING-0896` **68/68 CHECK PASS**, suite `V0896-DLM-WEB-LEARN-TURING-ALL-PASS`.

## Web fetch / provenance
- Fetched Wikipedia API `prop=extracts&explaintext=1&redirects=1` for `Turing_test`, `ELIZA`, `Loebner_Prize`, `Chinese_room`:
  - raw JSON + text stored under `data/web_turing_0896/` with source URLs in `sources.tsv` and SHA-256 hashes in `manifest.tsv` (CC BY-SA provenance; no weights).
- Built 5 QA pairs in `data/web_turing_pairs_0896.tsv` from first matching fetched sentences:
  - What is the Turing test? → Alan Turing / 1950-imitation dialogue sentence
  - What is ELIZA? → ELIZA early NLP program by Joseph Weizenbaum
  - Who created ELIZA? → same fetched sentence (contains Joseph Weizenbaum)
  - What is the Loebner Prize? → annual competition sentence
  - What is the Chinese room? → Chinese room argument sentence
- Pairs SHA-256 `b15130ca...e7edb0c`; fetched page hashes verified against manifest in gate.

## Native learning probe (same agent)
- Pre-load: `:dlpask What is the Turing test?` → `none|no_symbolic_match`; `:rtalk What is the Turing test?` → fallback (`FOCUS=web_learned` absent).
- `:dlpload data/web_turing_pairs_0896.tsv 10` → `dlpload 5`; `:dlpstatus learned_pairs=5`.
- Post-load: `:dlpask` matched for all five questions; `:rtalk What is the Turing test?` →
  `rtalk STATUS=ok|FOCUS=web_learned|RESPONSE=The Turing test was designed by Alan Turing...|EVIDENCE=web:dlp`.
- Same for ELIZA/creator, Loebner Prize, Chinese room; exact web-pair content verified in gate.

## Fresh adaptive blind Turing test (qwen4-max, 6 turns, fresh agent per arm)
- Baseline (no web pairs): `machine`, confidence 95, human_likeness 2, coherence 2; 6 turns.
- Weblearned (5 web pairs loaded): `machine`, confidence 93, human_likeness 2, coherence 2; 6 turns.
- **Web route usage during blind test: 0 turns** — the judge asked conversational breakfast/coffee/laugh/weather/arithmetic questions, none matching the Turing-test-domain web pairs. Both arms still showed canned repetition/context-tracking failures; web learning improved deterministic Turing-domain QA probes and did not change open-domain Turing verdict.

## Key finding
- Fetching Turing-test related Wikipedia data and loading it into native DLM works end-to-end at probe level (pre-fallback to learned answer), with verifiable provenance/hashes. For adaptive open-domain Turing test improvement, the web corpus needs broader conversational/experience data aligned with the judge's topic distribution, plus fallback/dialogue state fixes; domain QA pairs alone do not transfer to casual Turing dialogue.

## Limits
- Only 4 Wikipedia pages / 5 QA pairs; English Wikipedia text; single judge session per arm; no dynamic web search during dialogue; no per-turn Lean invocation; web router only triggers on DM unsupported/empty abstain.
