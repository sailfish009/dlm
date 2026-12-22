# dlm 0.0570 — real-web data-scale ladder in the DLM REPL

Base: dlm_v0.0569 (Maru v0.0006). Pre-registration: `00-prereg-0570.sh`
(`docs/prereg-0570-web-scale-ladder.sha256`), fixed before running the ladder.
This is a self-consistent mechanical language coverage/scale baseline, not a
truth claim about web facts.

## Added
- `data/web/web_scale_corpus.l`: generated from the real cached live fetch
  `data/web/obs_0528.txt` (17 simple.wikipedia.org pages, 45 mechanical
  open_sem sentence↔atom observations, provenance preserved).
- `src/dlm/web_scale.l`:
  - `:scaleload K` streams the next K pages into kernel facts, `pv-obs`
    observations and provenance records; learns content-keyed predicate frame
    templates `(pred, arity, kind, weight, visits)` from observed pairs;
  - `:scaleeval` evaluates the fixed held-out last 6 pages: mechanical parse
    baseline, learned-frame filtered parse, generation coverage, generation
    roundtrip and exact-surface rate, mechanical generation baseline;
  - `:scalestatus`, `:scalereset`; state persists via `:save/:load` hooks.
- `src/agent/web_scale_run.l` + `tools/run_scale_ladder_bench.py`: actual REPL
  stdin cumulative session (2 → 6 → 11 pages) and fresh-process load parity.
- `verify_agent.sh`: `G-WEB-SCALE-LADDER`; marker `V0570-AGENT-ALL-PASS`.

## Recorded ladder
| train pages | obs | admitted | rejected | templates | prov | held-out lparse | mparse | gencov | genrt | genexact |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | 6 | 6 | 0 | 6 | 2 | 3 | 16 | 3 | 3 | 0 |
| 6 | 13 | 13 | 0 | 11 | 6 | 3 | 16 | 3 | 3 | 0 |
| 11 | 24 | 24 | 0 | 20 | 11 | 4 | 16 | 4 | 4 | 0 |

- Fixed held-out = 6 pages, 21 observations.
- Mechanical parse baseline on raw held-out sentences is 16/21 (5 observations
  do not re-parse to the same atom due to corpus/parser mismatches); learned
  frame filtering hits 3→3→4/21 (shared predicates `have`/`form`), with 100%
  generation roundtrip on covered atoms and 0% exact-surface match (mechanical
  canonical sentences differ from raw web sentences). Mechanical generation
  baseline roundtrip is 21/21, exact surface 0/21.
- Fresh process `:load out/scale_ladder_state.l` reproduces all final metrics.
- `G-WEB-SCALE-LADDER PASS`; full `bash verify_agent.sh` ->
  `V0570-AGENT-ALL-PASS` (`out/verify_agent_0570.txt`).

## Honest limits
- Only 17 real cached pages / 45 observations; this is a small deterministic
  scale ladder and not a large-corpus or statistical generalization claim.
- Held-out target pairs come from the mechanical `open_sem` extractor itself,
  so this measures self-consistent mechanical/deductive language coverage,
  not external truth.
- Learned frames cover shared predicates (`have`, `form`) and cover 4/21
  held-out observations; coverage remains sparse.
- Exact surface match is 0 because generation uses canonical mechanical
  frames while the source web sentences contain modifiers/clauses.
