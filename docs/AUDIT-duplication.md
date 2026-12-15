# Audit — duplicated functionality in the current tree

Scope: `src/dlm/*.l`, `src/agent/agent.l`, `src/maru/source/{arc,patc,pattern}.l`.
Method: 264 `define-function`s extracted; identical-body groups and same-stem clusters
computed mechanically, then the clusters were probed in Maru. Every claim below is a gate
or a probe output.

## 1. Three rule-shape validators, with different strength — **and a crash**

    l-rule?   (logic.l)  head is l-atom?, body is a proper list of atoms      11+ call sites in evidence
    n-rule?   (neg.l)    same, but body literals may be (not atom)              1 occurrence, 0 callers
    bd-rule?  (boundary.l) only "car is rule, cdr non-empty, head is a 3-list"  2 call sites

Probe on a rule with a non-list body, `(rule (atom can (alice write report)) 5)`:

    GUARDS   (bd-rule? → true, l-rule? → (), n-rule? → ())
    ADMIT    (admit-rule BAD) → **core dump (rc 139)**

So the boundary guard added in 0.0487 is weaker than the core validator, a malformed rule
passes the guard, and the closure crashes on it. The exact class of defect 0.0487 was meant
to close is still reachable through this path.

`n-rule?` is dead: it has no callers, and its only difference from `l-rule?` (allowing `(not atom)`
literals) is not used anywhere.

## 2. Two atom validators, two list validators

    l-atom?  3-field structure + predicate symbol + argument list + all args are terms
    bd-atom? 3-field structure only

    l-list?  proper list (recursive, rejects improper tails)
    bd-list? `()` or pair — accepts improper lists

Probe: `(l-list? (cons 1 2))` → `()`, `(bd-list? (cons 1 2))` → `true`. The boundary accepts
an improper list as an observation argument, the core would not.

## 3. Three closure engines, two return protocols

    p-close (proof.l)  -> table                    (8 uses)
    n-close (neg.l)    -> (status table steps)     (11 uses)
    l-close (infer.l)  -> (status table steps)     (4 uses)

Probe on two `parent` facts with the ancestor rules:

    lengths  (5 5 5)      ; they agree on the result
    shapes   p-close returns the table itself, the other two return a triple

No semantic divergence was found — an earlier note of mine claiming "3 vs 5" was my own
probing error (`(l-nth (p-close …) 1)` on a list of facts). The real defect is the API split:
`pv-closure-with` unwraps a triple from `n-close`, while `certify-tag` uses `p-close`'s bare
table, so a reader must know which engine produced what.

## 4. Three append implementations

    l-append    76 uses, iterative with a reversal
    pcf-append   5 uses, recursive (in patc.l, which loads before logic.l)
    arc-append   3 uses, recursive (in arc.l)

They exist for load-order reasons, not semantics. `pcf-append` duplicates `l-append`
because `patc.l` is required by `boot.l` before `src/dlm/logic.l` is loaded.

## 5. Intentional, not duplication

- `keep/rem/some/…` are thin aliases of `arc-keep/arc-rem/…` (0.0488, documented, gate `G-ALIAS`).
- `p-shape?` (proof trees) vs `l-shape?` (lists) are different domains.
- `meta-fresh` and `pc-fresh` keep separate counters on purpose (independent name spaces).

## Priority

| # | finding | risk | cost to fix |
|---|---|---|---|
| 1 | weak `bd-rule?` allows a crash | **high** — reachable from the command boundary | **fixed 0.0489** (`bd-*` delegate to `l-*`, gate `G-DUP`) |
| 2 | `n-rule?` dead code | low | **removed 0.0489** |
| 3 | `bd-atom?`/`bd-list?` weaker than core | medium — accepted shapes that fail later with a misleading tag | **fixed 0.0489**: `(l-list? (1 . 2)) = ()`, `(bd-list? (1 . 2)) = ()` now |
| 4 | closure return-protocol split | low (readability) | wrap or rename |
| 5 | three appends | low | leave (load order) |

## Not measured here
- Whether `l-close` and `n-close` agree on *stratified* programs beyond this probe.
- Whether any duplicate has a performance cost; only correctness and API shape were probed.

## Status after 0.0489
Items 1–3 closed; `G-DUP` pins the six-way verdict agreement so the boundary cannot drift
weaker again. Items 4 (closure return protocol) and 5 (three appends) remain open by choice —
see `docs/release-0489.md` for why they are low risk.
