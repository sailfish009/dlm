# dlm 0.0567 — experimental REPL language understanding/generation acquisition loop

Base: dlm_v0.0566 (Maru v0.0006). Pre-registration: `00-prereg-0567.sh`
(`docs/prereg-0567-auto-lang-loop.sha256`), fixed before gate runs. This is a
bounded feasibility experiment toward continuous autonomous language learning,
not a claim of open-ended language acquisition.

## Added
- `data/lang/langloop_seed.l`: 4 kernel seed facts with novel predicates:
  `depend(alice,bob)`, `madeof(book,paper)`, `located(paris,france)`,
  `belongs(book,library)`.
- `src/dlm/lang_loop.l`:
  - `:langloop`: DLM scans known atoms, picks the next atom lacking a surface
    template, emits `LANG-PROBE` with a content-keyed atom, and waits for a
    human reply line.
  - input hook: the reply line is aligned against atom arguments (`os-nt`
    mechanical tokenization) to induce a content-keyed pattern
    `(0 "depends" "on" 1)`, etc.; stores template `(key pred arity pattern
    weight visits accepts)`; runs generate→parse self-test; automatically emits
    the next probe; ends with `LANG-DONE`.
  - `:langparse`: learned template first, then `os-term` mechanical fallback;
    `:langsay`: learned template generation with mechanical `web-say-atom`
    fallback; `:langstatus`, `:langselftest`.
  - templates persist via `:save/:load` (extra hooks; agent hook dispatch
    generalized to iterate hooks).
- `src/agent/agent.l`: `*extra-input-hook*` for pending reply lines; save/load
  hooks now iterate over lists; `line-dispatch` consults the input hook before
  ordinary command/sentence handling.
- `src/agent/lang_loop_run.l` + `tools/run_lang_loop_bench.py`: actual REPL
  stdin driver and four-arm scorer.

## Recorded results
- Mechanical baseline: `parse=0 gen=0 total=0/8`.
- Acquisition loop: `parse=4 gen=4 total=8/8`, probes=4, learn=4, done=true,
  self-test sequence `(1 1) (2 2) (3 3) (4 4) (4 4)`.
- Shuffled-surface control (same args, wrong literal construction): 4 templates
  learned, held-out `parse=0 gen=0 total=0/8`.
- Persistence: fresh process `:load` -> held-out `parse=4 gen=4 total=8/8`.
- `G-LANG-LOOP PASS`; full `bash verify_agent.sh` -> `V0567-AGENT-ALL-PASS`
  (`out/verify_agent_0567.txt`).

## Honest limits
- Acquisition uses human surface replies (the loop selects unknowns and
  self-tests, but does not infer novel constructions from raw web text alone).
- 4 patterns and 8 held-out pairs are a deterministic integration fixture;
  no statistical generalization claim. The next step is learning templates
  from web/sentence evidence and using generation feedback as a self-supervised
  signal, with the same held-out/shuffled gates.
