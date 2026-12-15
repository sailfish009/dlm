# dlm 0.0486 — the audit cannot pass vacuously

0.0485 closed with a stated hole: `p-deps` assumes the `(pr n subst children)` encoding, so a
proof in any other shape yields **no dependencies**, and "no dependencies ⊆ observed" is
true. The audit would pass while checking nothing.

## Contract and strict audit (`src/dlm/audit.l`)
A proof node is `(given id)` or `(pr n subst children)`; anything else violates the contract.
`p-shape?` walks the whole tree with a `while` loop (mutual recursion is not available in
Maru's definition order — a helper calling `p-shape?` before it is defined fails to compile).

    (audit-strict proof observed)
      -> (ok deps) | (rejected deps) | (invalid why)

## Measured
    AUX-SHAPE      true                      ; the real proof obeys the encoding
    AUX-DEPS       (mt0)
    AUX-GEN        (rejected (mt0))          ; synthetic dependency, rejected
    AUX-BAD        (invalid shape)           ; (pr 0 () ((mystery x)))
    AUX-BAD2       (invalid shape)           ; (weird thing)
    AUX-EMPTY      (invalid shape)           ; (pr 0 () ())
    AUX-EMPTY-SHAPE ()
    AUX-OK         (ok (f0))                 ; observed dependency, accepted

The three malformed proofs are now refused instead of passing silently.

## The prediction that came out differently
P3 pre-registered `(invalid no-deps)` for the empty-children proof. The measurement is
`(invalid shape)`, because the shape check already requires a non-empty children list. That
makes the `no-deps` branch **unreachable**: a shape-valid proof cannot lack `given` leaves.
Recorded as D1 in `00-prereg-0486.sh`. The intent — an empty proof must not pass — is
satisfied; only the label differed, and the branch is now known to be defensive rather than
exercised.

## Two Maru facts this version cost time on
1. **No mutual recursion across definitions.** `l-map-shape` calling `p-shape?` and vice versa
   fails at load; the tree walk is inlined as a `while` loop.
2. **`cond` has no `else`** — the catch-all is `true`. Using `else` produced
   `encode/symbol: failed for else`, the same class of failure as `match-case`'s missing
   `else` found in 0.0480.

## Verified
    G-AUDIT (0.0485) and G-AUDIT2 (this version) both pass
    V0486-ALL-PASS (43 agent gates)   V0486-TLS-ALL-PASS
    self-host fixed point             PASS (image1 == image0)

## Boundaries
- `p-shape?` checks structure, not provenance: a fabricated `(given "f9")` is shape-valid and
  passes if `f9` is in the declared observation set. That remains the symbol-table problem
  recorded in `docs/prereq-index-and-ids.md`.
- The audit is still a reporter. `admit-rule` does not consult it; routing it into admission
  changes dialogue behaviour and needs its own pre-registration.
- `no-deps` is dead code by construction. It is kept as a guard against a future proof
  encoding whose leaves are not `given` nodes.
