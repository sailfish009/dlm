# dlm 0.0474 — a clause surface with the deductive contract attached

The Arc surface (0.0470–0.0471), pattern compilation (0.0472) and compact rewriting
(0.0473) were substrate. This release adds the layer they were for: Shen `defprolog`
style clauses over the **existing** DLM kernel, with the contract that makes the
kernel usable as a learning substrate.

## Surface
```lisp
(clause (l-atom 'ancestor (list (l-var 'x) (l-var 'z))) <-
        (l-atom 'parent (list (l-var 'x) (l-var 'y)))
        (l-atom 'ancestor (list (l-var 'y) (l-var 'z))))
```
`clause` is a `define-form`: the arrow surface expands to `(l-rule HEAD (list BODY...))`.
No new engine, no new term representation — the layer above composes the layer below.

## Contract (four outcomes, none silent)
| outcome | meaning |
|---|---|
| `(ok proof)` | proof found; `deduce-proved` re-checks it with `p-proof-check` |
| `(no-match)` | no proof within budget |
| `(exhausted)` | budget spent — **distinct from failure** |
| `(invalid why)` | contract violation, e.g. stratification |

`deduce-closed` maps `n-close`'s status onto the same protocol, so negation is a
reported condition rather than a silent empty result.

## Verified
    DD-RULES 2                 ; clause form produced 2 rules
    DD-OK ok                   ; ancestor(0,3) from a 3-link chain
    DD-PROOF-DEPTH 4           ; proof term depth
    DD-NO (no-match)           ; ancestor(0,9)
    DD-EXH (exhausted)         ; budget 0 on a cyclic rule set
    DD-CERT (ok certified)     ; p-proof-check re-verified the proof
    DD-CLOSED (ok closed)      ; n-close path
    DD-UNSTRAT (invalid unstratified)  ; negated predicate in a rule head

    G-DEDUCE PASS
    offline suite (35 agent gates)   V0474-ALL-PASS
    TLS suite (9 blocks)             V0474-TLS-ALL-PASS
    self-host fixed point            PASS (image1 == image0)

## The exhaustion case is the interesting one
A cyclic rule pair (`loop :- loop2`, `loop2 :- loop`) does **not** exhaust at budget
50, because the kernel's active-goal table prunes the cycle. It exhausts at budget 0.
So "budget spent" is a real, reachable state and the gate can assert it — but the
distinction only appears when the budget is smaller than the work, which is exactly
the condition a learning loop will sit in.

## Boundaries
- Neither the clause surface nor the contract adds proof search power; both delegate
  to `p-prove` / `n-close`.
- `deduce-proved` re-checks with the same kernel that produced the proof, so it
  proves internal consistency, not soundness against an independent checker.
- Stratification is the kernel's EDB rule (a negated predicate may not head a
  clause); it is not a general cycle analysis.
- No clause indexing or tabling beyond what `proof.l` already does.
