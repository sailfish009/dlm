# dlm 0.0470 — compact surface for Maru: `[...]` and an Arc library

Maru is self-hosting. The goal here is a shorter surface for the code DLM writes —
token cost tracks surface length — without giving the meta-layer a bigger tree.

## Design rule
Reader sugar expands **immediately to core s-expressions**. `[f a b]` becomes
`(lambda (_) (f a b))` at read time, so the expander, evaluator and proof kernel
continue to see one tree kind. Compactness is bought at the surface only.

## What was added
- `src/maru/source/evaluator/reader.l`: `[` … `]` → implicit lambda. Placeholders are
  `_` (single argument) and `_1 _2 _3` (multiple), collected in first-appearance order.
- `src/maru/source/arc.l`: `arc-keep`, `arc-rem`, `arc-some`, `arc-all`, `arc-accum`,
  `arc-dedup`, `arc-compose`, `arc-complement`.
- `tools/selfhost_fixedpoint.sh`: the tree had no working fixed-point check (the
  upstream script expects `src/maru/build.sh`, absent here). This one builds image0
  from `runtime/seed/maru-seed` and self-builds until `.ll` stops changing.

## Measured
    ([+ _ 1] 2)                  -> 3
    ([+ _1 _2] 3 4)              -> 7
    (map [* _ 10] (1 2 3))       -> (10 20 30)
    (arc-dedup '(1 2 1 3 2))     -> (1 2 3)
    ((arc-compose [* _ 2] [+ _ 1]) 5) -> 12

    G-ARC (10 assertions)                 PASS
    offline suite (32 agent gates)        V0470-ALL-PASS
    TLS suite (9 blocks)                  V0470-TLS-ALL-PASS
    self-host fixed point                 PASS (image1 .ll == image0 .ll)

## Two failures worth recording
**1. `quote` of fixed-form symbols.** Building `'lambda`/`'begin` inside the reader
fails at compile time ("No handler for fixed form: (Fixed<.quote> begin)"), and
`equal` is not yet available at reader.l's load position — it lives in `boot.l:217`,
after `eval.l` loads the reader. The implemented version constructs symbols with
`string->symbol` and compares with `string-compare`.

**2. A textual `lambda` → `[...]` rewrite is unsound.** Converting the 11 existing
single-argument lambdas by regex produced `(lambda () (not (l-term? _)))` for nested
lambdas: the inner parameter was renamed to `_` as well, leaving an empty parameter
list and a free variable. It saved only 123 characters (0.23%) and broke the build.
Reverted. A safe conversion must be AST-level, and the token win should be measured
on **generated** artifacts (rules and candidates the model emits), not on the
hand-written core.

## Boundaries
- `[...]` takes one expression; `[a b c]` is a call, not a `begin` sequence.
- No symbol-level sugar yet (`f:g` composition, `~f` complement). `:` and `~` are
  already legal symbol characters, but 0 structural uses exist in the tree, so adding
  them is a separate, reversible step.
- `{ ... }` still reads as an ordinary list; reserved for a relation/theory literal.
- Arc's `fn`/`def`/`with`/`aif` are not implemented; only the list combinators.
