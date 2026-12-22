# dlm 0.0571 — active novelty curriculum over live-fetched web corpus

Base: dlm_v0.0570 (Maru v0.0006). Pre-registration: `00-prereg-0571.sh`
(`docs/prereg-0571-active-web-curriculum.sha256`), fixed before the live fetch
and curriculum runs.

## Added
- `tools/fetch_live_corpus.py` + `out/live_obs_0571_raw.txt`: live Maru HTTPS
  fetch of fixed 33 simple.wikipedia.org summary titles (32 succeeded; Earth
  recorded as empty/fetch-fail) with provenance.
- `data/web/web_live_corpus.l`: 33 pages sorted by title, 81 mechanical
  open_sem sentence↔atom observations with provenance; fixed held-out =
  every 4th page (indices 3,7,11,15,19,23,27,31; 27 held-out observations).
- `src/dlm/web_active.l`:
  - `:wseq K` fixed-order pool loading; `:wactive K` picks remaining training
    page maximizing novelty score `2*new_predicates + new_frames + obs_count`;
  - `:weval` fixed held-out evaluation (learned-frame filtered parse, mechanical
    parse baseline, generation coverage/roundtrip/exact, mechanical generation
    baseline);
  - `:wstatus`, `:wreset`; active state persists via `:save/:load`.
- `src/agent/web_active_run.l` + `tools/run_active_curriculum_bench.py`.
- `verify_agent.sh`: `G-ACTIVE-WEB-CURRICULUM`; marker
  `V0571-AGENT-ALL-PASS`.

## Recorded results (12-page budget, chunks 4/4/4)
| arm | pages | obs | admitted | rejected | templates | preds | prov | held-out lparse | mparse | gencov | genrt | genexact |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| sequential | 4/8/12 | 13/15/22 | 13/15/22 | 0 | 6/6/8 | 6/6/8 | 4/8/12 | 13/13/13 | 27 | 13 | 13 | 0 |
| active novelty | 4/8/12 | 19/33/45 | 18/32/44 | 1 | 10/16/20 | 10/16/20 | 4/8/12 | 13/14/15 | 27 | 13/14/15 | 13/14/15 | 0 |

- Active novelty doubles learned templates at the same 12-page budget
  (20 vs 8) and improves held-out learned-frame parse (15 vs 13 of 27);
  generation roundtrip is 100% on covered atoms in both arms.
- Active arm has 1 rejected duplicate atom (kernel dedup accounting); no truth
  label is attached to it.
- Fresh process `:load out/active_curriculum_state.l` reproduces active final
  evaluation/status exactly.
- `G-ACTIVE-WEB-CURRICULUM PASS`; full `bash verify_agent.sh` ->
  `V0571-AGENT-ALL-PASS` (`out/verify_agent_0571.txt`).

## Honest limits
- 33-page live-fetched cache (32 successful pages, 81 observations), 12-page
  training budget, deterministic held-out rule. This is a small cached
  curriculum experiment, not a statistical truth/generalization claim.
- Held-out target pairs are mechanical open_sem extraction outputs; exact
  surface match remains 0 because generation uses canonical mechanical frames.
- Active score is a fixed novelty heuristic; it improves template/predicate
  coverage at equal page budget, not verified semantic quality.
