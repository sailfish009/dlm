# dlm 0.0472 — Shen patterns compiled to test trees

`pattern.l` (0.0404) matches Shen-style patterns with a runtime interpreter
(`pat-match1`). This release adds a compiler that turns a pattern into nested
`pair?`/`car`/`cdr`/`equal` tests, and proves the two agree.

## What was added
`src/maru/source/patc.l`:

- `pg` — recursive generator: pattern, value expression, bindings expression →
  s-expression. Fresh variables are numbered (`h`, `r`, `b` + counter) so nested
  patterns never shadow each other.
- `pat-compile` — returns `(lambda (pcv) ...)`, i.e. a matcher value.

Supported subset: `_`, uppercase variables, literals, `(quote e)`, fixed-length
list patterns, dotted tails. Protocol identical to `pattern.l`:
`(ok bindings)` / `(no-match)` / `(invalid reason)`.

## Verified
    PATC-ALL true            ; 15/15 cases: interpreter == compiled
    PATC-N 15
    PATC-SAMPLE1 (ok ((X . 3)))
    PATC-SAMPLE2 (no-match)          ; repeated variable X must agree
    PATC-SAMPLE3 (ok ((Y . 8) (X . 9)))  ; nested list pattern
    PATC-ISTEPS 9  PATC-CSTEPS 0     ; compiled path consumes no interpreter steps

    G-PATC PASS
    offline suite (33 agent gates)   V0472-ALL-PASS
    TLS suite (9 blocks)             V0472-TLS-ALL-PASS
    self-host fixed point            PASS (image1 == image0)

The step counter is the interesting number: the interpreter takes 9 steps on the
nested case, the compiled matcher takes **zero** `*pat-steps*` because no
interpretation happens — the structure is the code.

## Boundaries
- Bindings order differs between the two (the gate compares them as sets, both
  directions). `assq`-based lookup makes order irrelevant to callers.
- Not compiled: `where` guards, `exhausted` budget semantics, and the
  `(invalid quote-pattern)` case is generated but only checked structurally.
- Compilation happens through `eval` at runtime; a `define-form` that expands at
  load time is possible but not yet wired.
- The generator targets the DLM's tuple shapes (depth ≤ 3, arity ≤ 4); deeper
  patterns work but were not part of the case grid.
