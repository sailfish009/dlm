# dlm v0.0615 — iterative DLM REPL input path

Base: `dlm_v0.0614`. Prereg: `00-prereg-0615.sh` (`00-prereg-0615.sha256`).

## Single improvement

`src/agent/agent.l`:
- `repl-loop` rewritten from recursive per-byte calls to an iterative `while`
  byte/line loop with the same dispatch/counters/quit/EOF semantics;
- during the long-line test the recursive tokenizer was also found to hit the
  same call-depth guard, so the same input-path change makes `ds-rev`,
  `ds-chars`, and `ds-split` iterative.

## Observed

- Root cause reproduced: input size alone triggers
  `FATAL: infinite recursion guard triggered at call depth 10001`
  (`1000` spaces or `1000` empty lines before `:dlstatus`; old runtime rc20).
- New path:
  - 9000-space line `:dlstatus` rc0;
  - 1500 empty lines + `:dlstatus` rc0;
  - 4 facts + 4 prohibitions + 2 negative parses + conflict + holds +
    save/load all pass;
  - existing arity-2 / arity-3 / negation / bridge benchmarks preserved.
- Gate `G-DED-REPL-ITER PASS`, suite `V0615-AGENT-ALL-PASS`.

## Note

The initial prereg listed only `repl-loop`; the 9000-space prediction exposed
the tokenizer recursion (`ds-chars`/`ds-split`/`ds-rev`) in the same input
path, and that was fixed under the same single input-path variable. Only the
targeted gates above were run; full `verify_agent.sh` (~1 h+) was not rerun.
