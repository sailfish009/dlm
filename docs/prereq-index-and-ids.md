# Two prerequisites recorded before they are needed

These came from reviewing MLIR's AffineExpr and symbol-table infrastructure. Neither is
implemented; each is a precondition for a capability the DLM does not have yet. Recorded
so that the precondition is not discovered after the capability is built.

## 1. Canonical form is a precondition of indexing, not of correctness

Measured on `dlm_v0.0484`: two alpha-equivalent rules
(`can(X,write,report) :- can(X,read,report)` with `X` and with `P`)

    A1 (accept 1)     A2 (reject vacuous)
    KEY1 (can (var x) write report)   KEY2 (can (var p) write report)
    ALPHA-EQ ()

The duplicates are already caught **semantically** by the vacuity test, so no canonical
form is needed for soundness. `l-atom-key` is `(pred . args)` (`src/dlm/logic.l:65`), so
variable identity and argument order are part of the key.

Canonical form becomes necessary the moment a *syntactic* index is introduced (candidate
retrieval by predicate/argument), because alpha-variants would be indexed separately and
joins would be missed. If indexing is built, the canon step comes first: alpha-rename
variables in order of first occurrence, and fix argument order conventions.

## 2. Stable identifiers are a precondition of proof persistence

Fact identifiers are positional: `mkfacts` re-issues `f0,f1,…` on every `rebuild`
(`src/agent/agent.l:31-36`). Measured:

    FACTS1 ((fact f0 (parent a b)) (fact f1 (parent b c)) (fact f2 (parent c d)))
    RET     (ok facts 2)          ; retract (a b)
    FACTS2 ((fact f0 (parent b c)) (fact f1 (parent c d)))

`(given f1)` before the retraction and after it denote different atoms. This is harmless
**today** for two reasons, both verified:
- proofs are transient — only rules are persisted (`pv-admitted`), never a proof;
- the proof cache stores whole fact records including the id, and `p-cache-live?`
  (`src/dlm/proof.l:200-201`) tests membership, so a shifted id becomes a cache miss.

It becomes a defect the moment either changes: persisting proofs, or keying a cache on
atoms alone. Stable ids (monotonic allocator or content addressing) must precede either.
