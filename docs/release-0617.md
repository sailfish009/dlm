# dlm v0.0617 — autonomous nondet live web acquisition -> learning -> multi-turn dialogue

Base: `dlm_v0.0616`. Prereg: `00-prereg-0617.sh`
(`00-prereg-0617.sha256`).

## Change

Added `src/dlm/web_dialog.l` (loaded via `channel.lst`), `src/agent/web_dialog_run.l`,
and `tools/run_web_dialog_bench.py`.

All selection, fetch, learning, inference and dialogue run in DLM/Maru Lisp
through the actual REPL stdin loop:

- `:wdcollect K MODE` uses Maru nondeterministic choice primitives
  (`choice-of-list`, `choice-bind`, `choice-map`, `choice-take`) to select
  titles from a bounded title frontier, fetches live simple.wikipedia.org
  summaries via `https-open` inside the DLM REPL, records per-observation
  source titles, and learns sentence<->atom surface template patterns from new
  observations. A cached-corpus fallback exists and is counted separately.
- Natural-language question lines ending with `?` are handled by a DLM input
  hook (`wd-input-hook`):
  - intent (`what`/`where`/`who`/`can`/`do`), topic extraction, pronoun
    follow-up resolution via `pv-wd-last-topic`;
  - answer synthesis from DLM `pv-obs` templates/canonical frames with source
    citations;
  - unknown-topic abstention (`I do not know yet.`);
  - `:wdretract TOPIC` removes matching kernel facts, hides topic in dialogue,
    and persists; `:wdmetrics`, `:wdstatus`, `:wdreset` inspect state;
  - `:save`/`:load` hooks persist the web observations/facts/provenance,
    templates, sources, context and retraction state.

## Observed (live run)

- `:wdcollect 4 1`: `mode 1 picks 4 branches 6 pages 4 live 4 cache 0 obs 12
  templates 12`.
- Baseline before learning: 8/8 questions abstain (`facts 0`, `I do not know
  yet.`).
- After learning:
  - q1 `what is water?` -> `water is in atoms. water is compound.` source `Water`
  - q2 `where is it?` -> `water is in atoms.` source `Water` (context water)
  - q3 `what is france?` -> `france is in europe. france is country.` source `France`
  - q4 `where is it?` -> `france is in europe.` source `France`
  - q5 `what is ice?` -> `ice is name. ice is cold.` source `Ice`
  - q6 `what is acid?` -> `acid is in compound. acid is type. acid has changed.` source `Acid`
  - q7 `what is zorblax?` -> `I do not know yet.` abstain yes
  - q8 `where is it?` -> `acid is in compound.` source `Acid` (unknown turn did
    not overwrite context)
  - `:wdretract water` -> q `what is water?` abstain yes, france answer preserved
- Persistence: fresh `:load` reproduces water/france answers, pronoun follow-up,
  sources and metrics; retract-state load keeps water abstained and france
  answer preserved.
- Metrics: `templates 12 covered 12 roundtrip 12 safe 0 exact 0`.
- `G-WEB-DIALOG-CONV PASS`, `V0617-AGENT-ALL-PASS`.

## Targeted regression results (all PASS)

- `G-WEB-LOOP` cached nondet query corpus (`WEB-BENCH PASS`)
- `G-LANG-LOOP` (`LANG-BENCH PASS`)
- `G-ACTIVE-WEB-CURRICULUM` (`ACTIVE PASS`)
- `G-WEB-SCALE-LADDER` (`SCALE-LADDER PASS`)
- `G-DED-LANG-BRIDGE` (`G-DED-LANG-BRIDGE PASS`)

## Honest limits

- Acquisition uses a bounded 8-title frontier and 4-page live budget; this is
  not open-web crawling or statistical generalization.
- Live fetch succeeded 4/4 in this run (`live 4 cache 0`); network dependence
  remains, with cached fallback recorded separately.
- Learned full-sentence surface patterns have contentful literals (safe 0,
  exact 0), so answer synthesis conservatively falls back to canonical
  `web-say-atom` frames. Grounding, follow-up context, provenance, abstention
  and retraction are measured; exact-surface paraphrase remains the next
  language-learning target.
- Only targeted gates and the new gate were run; full `verify_agent.sh`
  (~1 h+) was not rerun.
