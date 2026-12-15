# Review — compactness and symbolic elaboration, taken together

The two axes were run as separate experiments (0470–0478 surface, 0479–0487 symbolic
layers). This note reads them against each other and records where they actually meet.

## 1. Every compact form is a metaprogram

`[..]`, `fn`, `def`, `mac`, `with`, `aif`, `awhen`, `clause`, `match` are all `define-form`
expansions: a surface form rewritten into core s-expressions at load time. Compactness *is*
symbolic elaboration with a size budget. The interesting question is therefore not "is
shorter better" but "what does this expansion delete or precompute".

## 2. What each experiment measured

| feature | what the expansion does | chars | tokens | time | capability |
|---|---|---|---|---|---|
| `[f _ ...]` (0475, generated code) | deletes `(lambda (x)` + closing paren per use | −35.6% | −35.1% | — | — |
| `[..]` in the hand-written core (0473/0479) | same, but only 4–7 uses | −0.31% / −0.11% | — | — | — |
| `clause HEAD <- BODY` (0475 pair) | replaces `l-rule` + `list` markers | −4% | −4% | — | — |
| `match` (0480/0481, 4 validators) | replaces a runtime interpreter with a test tree | −16.5% | 0 | **−34%** | 0 interpreter steps vs 10.3M |
| `keep/rem/...` aliases (0488) | renames an identifier | −48 chars | **0** | — | — |
| `deduce`'s four outcomes (0474) | adds `exhausted`/`invalid` | — | — | — | lost cause now distinguishable |
| proof audit (0485/0486) | adds dependency extraction | — | — | — | over-generalization now checkable |

Three separable laws fall out:

1. **Token savings track tokens deleted, not characters removed.** Brackets, `lambda`
   parameter lists and marker tokens are tokens; an identifier is one token at any length.
   Hence `[..]` pays −35% in generated code, `clause` pays −4%, and renaming pays 0.
2. **Time savings require the abstraction to be compiled away.** `match` costs 0 interpreter
   steps because the pattern *is* the code; `match-case` costs 10.3M because the pattern is
   *data* interpreted at run time. A surface form only buys speed when its expansion
   precomputes control flow.
3. **Capability gains come from contracts, not from the surface.** `exhausted`, `invalid`,
   `rejected`, and the dependency audit are protocol changes. No amount of bracket removal
   produces them.

## 3. Where the two axes do not meet: our own code

Measured in this tree:

    src/dlm/meta.l     102 lines   [=0  arc-=0  lambda=2  clause=0
    src/dlm/audit.l     36 lines   [=2  arc-=0  lambda=0  clause=0
    src/dlm/boundary.l  45 lines   [=0  arc-=0  lambda=0  clause=0
    src/dlm/deduce.l    42 lines   [=0  arc-=0  lambda=0  clause=1  (the definition itself)
    src/dlm/uneval.l     8 lines   [=0  arc-=0  lambda=0  clause=0

    core totals: lambda=5, arc-*=0

**The symbolic layers were written in plain s-expressions.** Compactness was measured on
synthetic snippets (0475) and on four core lambdas (0473), never on the machinery that
carries the symbolic work. So the claim "compact surface helps symbolic elaboration" has
been *assumed* by the design and *never measured* on the thing it is supposed to help.

## 4. Why the connection should exist anyway

- The pattern compiler (`patc.l`) is itself symbolic code that made a compact form (`match`)
  cheap to add. Symbolic advancement lowered the cost of a compactness feature.
- Conversely, the meta layer's over-generalization was made checkable only because the proof
  encoding was explicit — a symbolic decision, not a syntactic one.
- In the other direction, a compact surface is what makes a symbolic module *writable at
  scale* by a model: `deduce.l`'s clause form exists to remove `list`/`l-rule` markers from
  hundreds of candidate clauses. That payoff is proportional to the number of clauses a
  model emits, which is exactly what 0475 measured on snippets and never on a real module.

## 5. The experiment that would join them

Pick the smallest symbolic module with real content — `audit.l` at 36 lines — and rewrite it
in the compact surface (`[..]`, `keep`, `cond`-free dispatch, `clause` where applicable) with:

- equivalence: `G-AUDIT`/`G-AUDIT2` unchanged (behaviour is registered);
- chars and proxy tokens for the module;
- wall clock on the audit corpus (the module is called per proof in the gate);
- a control: the same rewrite with identifiers shortened only, to show that the gain comes
  from deleting structure.

Expected from the laws above: a token win roughly proportional to the number of `lambda`and `list`-marker sites (audit.l has few), so the honest prediction is **small** — and that
prediction is the point. If compactness does not pay on a 36-line symbolic module, the
"generation at scale" argument needs a clause-count experiment (hundreds of `clause`
forms), not a module rewrite.

## 6. What this review changes

Nothing in the code. It changes what the project may claim: the surface is measured on
generated snippets and on a hot validator, and the symbolic layers are measured on
capability. The bridge between them — compact symbolic code — is still unmeasured.
