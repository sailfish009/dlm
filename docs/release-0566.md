# dlm 0.0566 — cached web search, nondeterministic extraction, kernel gate, surface dialogue

Base: dlm_v0.0565 (Maru v0.0006). Pre-registration: `00-prereg-0566.sh`
(`docs/prereg-0566-web-deductive-loop.sha256`), written before the gate runs.

## Added
- `src/dlm/web_corpus.l`: deterministic 3-query × 3-page local web cache
  fixture (`water`, `france`, `ice`) with HTML snippets; top-ranked page carries
  one noise fact, while gold facts are corroborated across pages.
- `src/dlm/web_loop.l`:
  - `:websearch QUERY` — nondeterministic arm: Maru
    `choice-of-list`/`choice-bind`/`choice-take` stream over matching pages and
    open_sem atom candidates; support count >= 2; kernel consistency gate
    (duplicate, prohibited, negation check); provenance/observation recording.
  - `:websearch-det QUERY` — deterministic baseline reading only the top page.
  - `web-say-atom` / `web-say-list` — mechanical surface generation for
    `have`/`can`/`in`/unary/binary open atoms; `web-roundtrip-atom?` checks
    `os-nt`/`os-term` roundtrip.
  - `:webask TOPIC` — answers from learned web facts through the REPL.
- `src/agent/agent.l`: `*extra-repl-hook*` hook before the unknown-command
  branch; no change to existing REPL commands.
- `src/agent/web_loop_run.l` + `tools/run_web_loop_bench.py`: actual REPL stdin
  driver and deterministic/nondet held-out scorer.

## Recorded results
- `WEB-BENCH det    TP4 FP3 FN4 P=0.571 R=0.500` (top page only).
- `WEB-BENCH nondet TP8 FP0 FN0 P=1.000 R=1.000` (all matching pages,
  support >= 2; noise facts appear on one page only).
- REPL dialogue: `:websearch water` then `:webask water` returns
  `water has tension.; water can dissolve salt.; water is liquid.`;
  `WEB-OBS 3`, `WEB-PROV 3`, `WEB-RT true`.
- `G-WEB-LOOP PASS` in `verify_agent.sh`; full suite marker
  `V0566-AGENT-ALL-PASS` (`out/verify_agent_0566.txt`).

## Honest limits
- The web cache is a deterministic fixture (no live network in the gate);
  HTML cleaning, sentence splitting, open predicate parsing, choice-stream
  search, kernel admission, surface generation and roundtrip are the real
  Maru Lisp code paths.
- The corpus has 3 queries and 8 gold facts; it is an integration gate, not a
  statistical generalization claim. Live HTTPS fetching is available in the
  existing `https-open-read` path and can replace the cache in a later run.
