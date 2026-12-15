# Release 0.0500 — the three-surface combination matrix: savings are additive, no synergy

## Question
Arc surface (`[...]`, `fn`/`def`/`with`), Shen-style pattern matching (`patc.l` `match`), and the
Shen `clause` surface (deduce.l) each have measured single-axis savings (0.0472–0.0481, 0.0475).
This release asks whether **combining** them gives more than the sum: superadditive synergy.

## Harness
`tools/gen_synergy_corpus.py` writes 7 arms of one 4-function module
(`out/synergy/arms/<tag>.l`, definitions in `<tag>.txt`); `tools/measure_synergy.py` counts proxy
tokens and runs each arm for semantic equality and load time.

| function | which axis applies |
|---|---|
| `s-var?` `(var N)` test | pattern only |
| `s-atom?` `(atom P Args)` test | pattern and Arc (lambda in `l-any?`) |
| `s-rule` rule construction | `clause` only |
| `s-terms` filter | Arc only |

Arms: `base` (plain), `A`, `P`, `C`, `AP`, `AC`, `ALL`.

## Result: exactly additive, gap 0
    arm     tokens   chars   d_tok      ms   sem
    base       200     535      +0     128    ok
    A          190     511     -10     127    ok
    P          119     372     -81     126    ok
    C          198     531      -2     127    ok
    AP         109     348     -91     126    ok
    AC         188     507     -12     125    ok
    ALL        107     344     -93     127    ok

    savings: A=10 P=81 C=2   AP=91 AC=12 ALL=93
    additive prediction ALL = 93   actual 93   gap +0
    additive prediction AP  = 91   actual 91   gap +0
    additive prediction AC  = 12   actual 12   gap +0

Per-function tokens show where each axis acts:

    s-var?   52 → 20 (P)            s-atom?  97 → 44 (AP: A 4 + P 49)
    s-rule   30 → 28 (C)            s-terms  21 → 15 (A)

No superadditivity: the pre-registered criterion (gap ≥ 5 tokens and ≥ 5% of the sum) is not met —
the gap is 0 in all three combinations.

## Why additive (structural reason)
Each surface removes a different token class: pattern matching removes `car`/`cdr` chains (81
tokens), Arc removes `lambda` boilerplate (10), `clause` removes the `l-rule`/`list` wrapper (2).
No two of them act on the same tokens, so the savings simply sum.

## Runtime cost: none (P3)
Load time is 125–128 ms for every arm — a surface is expanded at load time by `define-form`, so
using it adds no runtime work. Combined saving on this workload is 46.5% of tokens (200 → 107).

## Interference found (P4)
`(match [a b] x true false)` returns `()` for both `(a b)` and `(1 2)`: the **reader** expands
`[...]` to `(lambda () (a b))` before `match` sees it, so the pattern becomes a literal list
pattern. Silent wrong answer with no error. Recorded in `src/agent/test_syn.l` and `G-SYNERGY`.

Surface composition otherwise works: nested `[...]`, `match` with `_` wildcard inside an Arc lambda,
and `clause` + `match` + `[...]` in one module all give the expected values.

## Gates
`G-SYNERGY` (54 gates) pins the per-arm token counts, the three gap lines, semantic equality (no
`DIFF`), and the interference probe. `V0500-ALL-PASS`, `V0500-TLS-ALL-PASS`, `V0500-SECRETS-ALL-PASS`,
`V0500-LANG-ALL-PASS`, self-host fixed point at generation 1.

## Next
The synergy question is answered negatively for token cost on this workload. What is left to test
is whether any workload can be superadditive — the obvious candidate is code where a pattern
binding replaces the argument a lambda would have closed over. 0.0501 searches for that
construct explicitly, or records that the search failed.
