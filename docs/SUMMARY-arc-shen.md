# Summary — Arc/Shen into Maru, compactness, and the MPL transfer (0.0470–0.0483)

Fourteen versions, one question: does giving the model a shorter surface and a
symbolic layer above the kernel actually buy anything measurable. Every claim below is
a gate output; rejected hypotheses are kept as rejected.

## What was built

| version | layer | what it added |
|---|---|---|
| 0470 | reader | `[f _ ...]` implicit lambda expanding to core s-expressions; `arc.l` combinators; a self-host fixed-point harness (the tree had none) |
| 0471 | surface | `fn`, `def`, `mac`, `with`, `aif`, `awhen`, `mappend` as `define-form`s |
| 0472 | patterns | `patc.l`: Shen-style patterns compiled to `pair?`/`car`/`cdr`/`equal` tests |
| 0473 | core rewrite | AST-level (span-preserving) `lambda → [ ]` conversion of `neg.l`/`proof.l` |
| 0474 | logic | `deduce.l`: `clause HEAD <- BODY` surface + `(ok)/(no-match)/(exhausted)/(invalid)` contract over the existing kernel |
| 0475 | measurement | token cost of **generated** code, standard vs compact |
| 0476–0478 | tooling | `:ask` (model as a participant), still demo, script consolidation (41 → 9), credential gate hardened |
| 0479 | core | `certify` routed through the clause contract: `exhausted` becomes a reported reason |
| 0480 | measurement | 3-arm comparison (manual / `match-case` / compiled `match`) |
| 0481 | core | compiled `match` adopted into `logic.l` for 4 validators |
| 0482 | meta | `meta.l`: memorize / anti-unify (LGG) / delete, metaprogram as data |
| 0483 | meta | dual complexity (program cost + metaprogram cost), ablation arms |

## The numbers that decided things

**Generated code is where compactness pays** (0475, 22 pairs):
    characters 976 → 629  (−35.6%)      proxy tokens 453 → 294 (−35.1%)      semantics 22/22
Per-pair spread: `keep0 −85%`, lambdas −62…−65%, `clause` vs `l-rule` only −4%,
`with` vs `let` +4%. The gain tracks **lambda density**.

**Hand-written core is where it does not** (0473, 0479):
    neg.l + proof.l   14 413 → 14 369   (−0.31%, 4 lambdas)
    agent.l           28 985 → 28 952   (−0.11%) → reverted under the pre-registered bar

**Interpreter vs compiler** (0480/0481, 200 k calls, identical checksum 111120000):

| arm | chars | interpreter steps | time |
|---|---|---|---|
| A manual `l-shape?`/`l-nth` | 606 | 0 | 12 936 ms |
| B `pattern.l` `match-case` | 593 | **10 300 000** | 56 556 ms |
| C compiled `match` | **506** | **0** | **8 015 ms** |

C was adopted (0481) after the criterion changed from characters to time — the change
is disclosed in `00-prereg-0481.sh`, including that it was made after seeing 0480.

**Symbolic on symbolic** (0474, 0479): routing `certify` through `deduce-query` made
`(reject exhausted)` a distinct outcome reachable from the dialogue path, while
`G-ADMIT` stayed 9→11→9→11.

## What failed, and why it is kept

| version | hypothesis | outcome |
|---|---|---|
| 0470 | textual `lambda → [ ]` rewrite | unsound on nested lambdas (inner parameter renamed); reverted |
| 0473 | compact rewrite of the core | −0.31% and `logic.l` unconvertible (old oracle binary) |
| 0479 H1 | compact rewrite of `agent.l` | −0.11%, below the 5% bar, reverted |
| 0480 M2 | characters −20% via pattern matching | −6.8%, **not adopted** at that bar |
| 0483 P3 | dual cost still prefers generalization | opposite: λ=1 selects memorization |
| 0483 (self) | "no intermediate λ", "crossover = 0.5" | both wrong; corrected below |

## Corrections I had to make to my own reports
- **0483**: Maru has no decimal literals, but ratios are exact in integers
  (`coverage*den − num*cost`), so λ=1/4 *is* expressible and selects generalization. The
  "crossover 0.5" was produced by two undisclosed choices — goal set and cost
  definition; measured values span 0.25 → 2.0. Defensible claim is the inequality
  `λ < Δcoverage/Δcost`, not a constant.
- **0480**: `match-case` has no `else` catch-all; the arm must use `_`, otherwise the
  branch returns `(no-match)` — truthy in an `if`.
- **0468/0475**: a corpus pair compared `map` against `mappend`; the semantic-equality
  gate caught it (21/22). Meaning equality is a gate, not an assumption.

## MPL transfer (Rule et al. 2024) — what actually moved
- **Metaprogram as data**: `meta-run` reduces a list of `(op arg)` forms deterministically. ✔
- **Anti-unification**: `(lg a b)` returns the least general generalization. ✔
- **The decisive representation finding**: an LGG added as a **fact** reaches nothing —
  facts are ground keys here, so a variable argument never matches. As a **rule head** it
  reaches held-out entities. Generalization lives in rule heads in a Horn kernel.
- **Dual complexity**: implemented, ablation arms run. In this discrete kernel it cannot
  express "generalize because evidence supports it"; coverage jumps by whole goals, so
  the cost term either loses completely (λ small) or wins completely (λ ≥ crossover).
- **Not transferred**: the likelihood over partial matches (Eq. 13). Without it the
  over-generalization is visible and unpunished — `zzz`, never observed, is derived.

## Gates and reproducibility
Agent gates 32 → 40 over the thread. Current tree: `V0483-ALL-PASS`,
`V0483-TLS-ALL-PASS`, self-host fixed point PASS (image1 `.ll` == image0), S1–S5
credential gates PASS. `tools/selfhost_fixedpoint.sh` was added because the tree had no
working fixed-point check; 3-generation + stripped-binary equality was verified manually
for 0.0475 and holds.

## Boundaries worth stating before anyone builds on this
1. The compact surface is a **generation-side** win (−35% on code a model emits) and a
   core-side non-event (−0.1…−0.3%).
2. The compiled matcher is faster on predicate-heavy validation (−38% time) and smaller
   (−16.5%), but the character bar that motivated it was never met.
3. `pattern.l`'s interpreter is unusable in the core hot path: 10.3M steps, 4.4× time.
4. The meta layer reaches but over-generalizes; a specificity or likelihood term is the
   open requirement, and §0483 showed it cannot be a fixed λ.
5. `signature.l` is still loaded and still unused (0 call sites); the MPL type-filter
   idea (§④) is untested.
