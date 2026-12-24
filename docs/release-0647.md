# dlm v0.0647 — recursive web acquisition + self-test + persistence

Base: `dlm_v0.0646` dual NL/Maru REPL bridge with persistence; runtime
`maru_v0.0027`. Prereg: `00-prereg-0647.sh`
(`00-prereg-0647.sha256`). Gate: `G-DLM-WEBCYCLE`; suite
`V0647-AGENT-ALL-PASS`.

## What was built

New REPL module `src/dlm/web_cycle.l`:

- `:webcycle K [MODE]` — calls existing `wd-collect` (live simple.wikipedia
  fetch with cached-corpus fallback), learns surface templates/facts in
  DLM, then generates a self-supervised `what is <topic>` question for
  every newly loaded observation and checks `wd-ask-core` answer facts,
  sources and topic containment; records pass/fail and failing topics,
  appends cycle record to shared dual history, and persists via existing
  `:save`/`:load` hooks.
- `:webask QUESTION` — grounded answer with encoded
  `topic|facts|abstain|sources|answer`.
- `:webstatus`, `:webreset` — cycle and web state counters.
- Existing `wd-retract` retraction remains available.

## Observed

- Session A: fresh REPL, two cycles (`:webcycle 4 0` twice):
  - 8 pages loaded (live 8/cache 0 in this run), total observations 29;
  - self-supervised tests **29**, pass **28**, fail **1** (failed topic
    `kind`), recorded in cycle result and dual history;
  - before cycle: `what is atom` abstained; after cycle 1: `what is water`
    answered with facts 2, source `Water`; after cycle 2: `what is atom`
    answered with facts 2, source `Atom`; `what is zebra` abstained;
  - state saved `out/webcycle_state.l`; A took 12.5 s.
- Session B: fresh REPL `:load state` only (no webcycle/wdcollect):
  - status loaded `2 cycles | 29 tests | 28 pass | 8 pages | 29 obs |
    29 templates | 8 live | 0 cache`;
  - `what is atom` / `what is water` reproduced facts/sources;
  - `:wdretract atom` then `what is atom` abstained;
  - dual history contained cycle records; B took 1.88 s.
- Session C control: fresh no-load/no-cycle: webstatus all zero and
  `what is atom` abstained; C took 1.33 s.
- Gate: `G-DLM-WEBCYCLE PASS`; suite `V0647-AGENT-ALL-PASS`.

## Interpretation / limits

- The self-supervised test is a self-consistency check over loaded
  observations/templates (facts+sources+topic containment); it is not an
  external truth oracle for web claims.
- One self-test failure (`kind`) remains recorded; the cycle reports it
  without silently dropping it.
- Live web fetch depends on network; cached corpus fallback is built into
  existing `wd-fetch-title`; gate accepts live/cache counts and checks
  knowledge/provenance behavior, not network availability.
- Recursive cross-cycle template revision/retraction policy and dual-bridge
  NL↔code cross-training on web facts remain future work.
