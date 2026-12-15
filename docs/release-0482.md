# dlm 0.0482 — a first-class metaprogram layer: memorize, anti-unify, delete

The MPL paper (Rule et al., *Nature Communications* 2024) searches over programs that
transform programs rather than over object-level programs. The DLM had no such layer:
`admit-rule` mutates global lists, and `logic.l` has `l-unify` but no
anti-unification. This release adds the smallest version of that layer and measures
what it does and does not buy.

## Added (`src/dlm/meta.l`)
| form | meaning |
|---|---|
| `(meta-run prog theory)` | deterministic reducer: a metaprogram is a list of `(op arg)` forms |
| `(memorize facts)` | load observations into the theory |
| `(lg a b)` | anti-unification: the least general generalization of two atoms |
| `(delete x)` | drop a fact or rule |

`meta-lg` resets a fresh-variable counter, keeps the shared skeleton and reuses the
same variable for the same `(a,b)` pair. On the test pair it returns
`(atom can ((var g1) read report))` — the predicate and the third argument are kept,
the differing subject becomes a variable.

## Measured
    ME-LGG       (atom can ((var g1) read report))
    ME-MEM-FACTS 2      ME-GEN-FACTS 3     ME-GEN-RULES 1
    ME-MEM-TARGET (no-match)                       ; carol, from memorization only
    ME-GEN-TARGET (ok (pr 0 (((var g1) carol)) ((given mt0))))   ; from the generalized rule
    ME-CERT       (ok certified)                   ; p-proof-check re-verifies
    ME-DET1       1                                 ; same program twice, same rule count
    ME-DEL        1                                 ; delete removes one fact
    ME-OVERGEN    (ok ...)                          ; zzz, never observed, also covered

## The representation finding
The first implementation added the LGG as a **fact**. It covered nothing
(`ME-GEN-TARGET` = `no-match`) because facts in this kernel are ground keys —
`l-lookup` matches on `(pred . args)` and a variable argument never matches. Making the
generalization a **rule** with a trivially-true body was what produced reach. In a
Horn kernel, generalization lives in rule heads, not in facts — this was the single
decisive design choice, and it was found by measurement rather than by reading.

## What this does not solve (and why ③ is next)
`ME-OVERGEN` shows the cost: the generalized rule covers `zzz`, an entity that was
never observed. MPL guards this with a dual-complexity prior (metaprogram length plus
reduced-program length) and a likelihood over partial matches. This release implements
neither, so the layer reaches held-out entities and over-generalizes at the same time.
The pre-registration predicted exactly this pair of outcomes (P4 reach, plus the
observation recorded as `ME-OVERGEN`).

## Gates
`G-META` (11 assertions) covers the LGG shape, memorization vs generalization reach,
determinism, delete, certificate re-verification and the over-generalization
observation. Offline `V0482-ALL-PASS` (38 agent gates), TLS `V0482-TLS-ALL-PASS`,
self-host fixed point PASS.

## Boundaries
- Only three metaprimitives; `Recurse`, `Compose`, `Subproblem`, `Variable` from
  Table 1 are not implemented, so recursion-shaped targets (the paper's 34.4% case)
  are out of reach here by construction.
- `lg` handles atoms with matching predicates and equal arity; `no-lg` otherwise.
- The theory is a list of facts and rules; there is no notion of theory identity or
  merging, so `delete` is positional and equality-based.
- No search over metaprograms yet: `meta-run` executes one given program. Searching
  the metaprogram space is ③'s job.
