# dlm 0.0473 — AST-level compact conversion, and what it costs

0.0470 failed to convert lambdas by text substitution. This release does it with a
span-preserving transformer and measures the result honestly.

## Tool
`tools/compactify.py` scans for `(lambda (x) BODY)` with string/comment awareness,
**skips** any body containing an inner binder (`lambda`, `let`, `let*`,
`define-function`, `define-form`, `fn`, `with`), and replaces only that span with
`[BODY[x:=_]]`. Everything else stays byte-identical — no re-indentation, no
re-flowing.

Two measurement traps were avoided:
1. A first emitter re-serialised whole files and reported −10.47% on `logic.l`. Of
   that, **−9.8% was whitespace normalisation**, not syntax. The tool now does span
   replacement, so only the syntax change is counted.
2. `logic.l` cannot be converted: `run.sh`'s oracle loads it through the **old**
   `maru-compiler` binary, which does not read `[...]`. Target moved to
   `neg.l`/`proof.l`, which the oracle never loads.

## Result
    src/dlm/neg.l     3632 -> 3621 (-11)   converted=1
    src/dlm/proof.l  10781 -> 10748 (-33)  converted=3
    TOTAL            14413 -> 14369 (-0.31%)

    G-COMPACT: neg 1 line, proof 3 lines changed; every change is `lambda -> [...]`; 0 whitespace changes
    offline suite (34 agent gates)   V0473-ALL-PASS
    TLS suite (9 blocks)             V0473-TLS-ALL-PASS
    self-host fixed point            PASS (image1 == image0)

The size effect is small (−0.31% of these two files, ~11 characters per converted
lambda). That is the honest number: `[...]` saves a fixed delimiter/parameter cost
per use, so the win scales with *how much code uses it*, not with file size.

## Reader fix found by this work
Converting a nested body exposed a real limitation: `arc-params` only scanned
top-level elements, so `[(not (l-term? _))]` produced `(lambda () …)` — an empty
parameter list with a free `_`. Placeholder collection now recurses into sublists
(skipping `quote`), and `arc-params-nested` replaces the old top-level scan.

## Boundaries
- Only single-parameter lambdas with binder-free bodies are converted (4 of 11
  candidates). Multi-parameter and shadowing cases are skipped by construction.
- `logic.l`, `infer.l` and `agent.l` are unconverted: the first is loaded by the old
  oracle binary; the other two are large and interact with global state, so they
  need their own version with their own measurement.
- The conversion is a one-shot edit; it is not re-applied automatically.
