# dlm 0.0485 — proof-dependency audit: what a derivation actually rests on

Lean-MLIR guards every core theorem with `#print axioms`, so a proof that leans on `sorry`
fails the build. The DLM has the raw material for the same check — every proof tree ends in
`(given id)` leaves — and 0.0483 had recorded, without a remedy, that an over-general rule
reaches unseen entities with no penalty. This release makes that failure checkable.

## Added (`src/dlm/audit.l`, 12 lines)
    (p-deps proof)        collect the fact ids a proof ends in
    (audit? proof obs)    true iff every dependency is in the declared observation set

Proof shape handled: `(given id)` and `(pr n subst children)`, recursing over children.

## Measured
    AU-DEPS-GEN  (mt0)              ; the 0.0482 LGG rule's proof rests on a synthetic fact
    AU-GEN-AUDIT ()                 ; false — not observed
    AU-GEN-CERT  (ok certified)     ; the certificate still verifies
    AU-DEPS-MEM  (f0)               ; memorization rests on an observed fact
    AU-MEM-AUDIT true
    AU-NARROW    ()                 ; narrowing the observed set flips the same proof to false

## What the numbers separate
Three properties that were previously conflated:

1. **Derivability** — carol is derivable from the generalized rule (`ok certified`).
2. **Soundness against the kernel** — the certificate re-checks; the derivation is correct
   *given the theory*, including its synthetic `mt-true` fact.
3. **Warrant** — the derivation does not rest on observation. `audit?` reports this
   separately, and `AU-NARROW` shows the verdict moves with the observation set rather than
   with the proof.

That separation is the point: 0.0483 tried to express "generalize because the evidence
supports it" with a scalar λ and failed. The audit answers the same question structurally —
not *how much* does this hypothesis cost, but *what does this proof stand on* — and it needs
no likelihood.

## What it does not do
The audit is a *reporter*, not an admission gate: `admit-rule` still accepts on
vacuity/conflict/certificate. Wiring it in changes what the dialogue accepts, so it belongs
in its own version with its own gates (G-ADMIT, G-DEDUCE, G-META are all registered against
today's behaviour). The library and the law ship now; the policy change is separate.

## Recorded prerequisites (from the MLIR review)
`docs/prereq-index-and-ids.md` records two preconditions that were previously implicit:
a canonical form is required *before* a syntactic index (alpha-variants are currently
rejected semantically, not syntactically — measured), and stable fact ids are required
*before* proof persistence (ids shift on retraction — measured; harmless today because
proofs are transient and the cache stores whole records).

## Verified
    G-AUDIT PASS (6 assertions)   V0485-ALL-PASS (42 agent gates)
    V0485-TLS-ALL-PASS            self-host fixed point PASS

## Boundaries
- The audit trusts the observation set handed to it; it cannot tell an observed fact from a
  fabricated one with a plausible id. That is a symbol-table problem, recorded as
  prerequisite 2.
- `p-deps` assumes the `(pr n subst children)` shape produced by `proof.l`; a different proof
  encoding would silently yield no dependencies and pass the audit vacuously. A gate that
  asserts a non-empty dependency set for a known derivation would be the next hardening.
