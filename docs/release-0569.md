# dlm 0.0569 — live REPL baseline: real HTTPS web + actual LLM-DLM dialogue

Base: dlm_v0.0568 (Maru v0.0006). Pre-registration:
`00-prereg-0569.sh` (`docs/prereg-0569-live-baseline.sha256`), fixed before the
live runs. No hand-labeled truth is asserted; criteria are provenance,
mechanical parse/roundtrip, protocol completion and kernel state.

## Added
- `src/dlm/web_loop.l`:
  - `:webfetch TITLE` — live Maru HTTPS fetch via `(dlm 'https-open
    "simple.wikipedia.org" 443 "/api/rest_v1/page/summary/TITLE")`;
    records `pv-obs`/`pv-prov`.
  - `:provenance` — returns `pv-prov` count and lines.
- `src/agent/live_web_repl_run.l`, `src/agent/live_llm_dialogue_run.l` — actual
  REPL stdin drivers for the two baseline arms.
- `tools/run_live_baseline.py` — starts the live Maru REPL sessions and the
  real `tools/llm_proxy.py` (`/research/models.json`), captures raw transcripts
  `out/live_web_raw.txt`, `out/live_llm_raw.txt`, and writes
  `out/live_baseline.json`.
- `tools/check_live_baseline_record.py` + `G-LIVE-BASELINE` offline recorded
  artifact gate; `verify_live_baseline.sh` reruns the live experiment
  (requires network and `/research/models.json`).
- `verify_agent.sh` marker `V0569-AGENT-ALL-PASS`.

## Recorded live results (observed 2026-12-19, network available)
### Live web arm (`./repl.sh` stdin, live simple.wikipedia.org via Maru TLS)
- Water: `https-open host simple.wikipedia.org ip 1734780640 bytes 4966 x509 32 sents 8 ok 2 other 6 atoms 3`.
- Ice: `https-open ... bytes 4455 ... x509 32 sents 4 ok 3 other 1 atoms 6`.
- `:webask water` -> `water is in atoms.; water is compound.`
- `:webask ice` -> `ice is name.; ice is cold.`
- `pv-obs = 6`, `pv-prov = 2`; both provenance lines start with
  `open simple.wikipedia.org ...`; status facts 0 derived 6 rules 2.
- W1–W4 PASS.

### Live LLM-DLM dialogue arm (`tools/llm_proxy.py`, model `deepseek-v4.1-flash-1214`)
- `:round` -> `ROUND-PARSE (ok 11 6 6)`, `ROUND-VERDICT (accept 1)`,
  `warrant 1` (grandparent rule, base tier, proof facts a-b / b-c).
- `:query` -> `(query ask (atom grandparent (a b)) cands 3)`, `:yes` ->
  `(answer yes ... cands 1)`.
- `:ask` free prose reply `Alice may read the report.` -> `READ m1 (abstain none)`;
  token-constrained reply `bob can read summary` -> `READ m2 (ingested ...)`.
- `:retract b c` -> stale report for the admitted grandparent rule;
  final status `(facts 1 derived 4 rules 3)`.
- L1–L4 PASS. Raw transcripts: `docs/demo/live_web_session.txt`,
  `docs/demo/live_llm_dialogue_session.txt`; JSON: `out/live_baseline.json`.

## Honest limits
- This establishes a **live provenance/protocol baseline**, not verified truth
  of the fetched text or LLM proposal. The fetched pages and live LLM output
  vary across runs; `out/live_baseline.json` records one observed run.
- Mechanical open_sem extraction is noisy (`Water -> water is in atoms.;
  water is compound.`); surface answers are mechanical renderings, not a claim
  of full natural-language correctness.
- Offline `verify_agent.sh` checks the preserved live artifacts via
  `G-LIVE-BASELINE`; `verify_live_baseline.sh` is the live rerun command and
  needs network plus `/research/models.json`.
