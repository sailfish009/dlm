# dlm 0.0480 — three arms for the pattern layer: adopted by neither bar

0.0479's review identified four structural reasons the core does not use
`match-case`/`patc.l`. This release builds the missing middle arm, measures all
three on the same workload, and applies the pre-registered bar.

## Arms
| arm | implementation | of `l-var?`, `l-atom?`, `l-rule?`, `l-fact?` |
|---|---|---|
| A | current manual `l-shape?`/`l-nth` | 606 chars |
| B | `pattern.l` `match-case` (runtime interpreter) | 610 chars |
| C | new `patc.l` `match` (define-form, direct `let` bindings, no alist) | 565 chars |

C is the arm the review asked for: `pcf` emits structural tests plus direct `let`
bindings; only a repeated variable becomes an `equal` test, and it is placed
*after* the bindings (the first version put it before, which left the variable
unbound — caught immediately).

## Measurement (200k calls, identical checksum required)
    arm A: chars=606  checksum=111120000  pat_steps=      0  time= 13440 ms
    arm B: chars=610  checksum=111120000  pat_steps=7500000  time= 43096 ms
    arm C: chars=565  checksum=111120000  pat_steps=      0  time=  8940 ms

    M1 equivalence        SUPPORTED (111120000 for all three)
    M2 chars >= -20%      REJECTED  (-6.8%)
    M3 time <= +5%        SUPPORTED (C is 33% faster than A)
    M4 interpreter steps  B: 7,500,000   C: 0

`*pat-total*` was added to `pattern.l` because `pat-match` resets `*pat-steps*` on
every call, so the existing counter cannot express cumulative cost — exactly the
trap the review flagged.

## Verdict: C is not adopted
The pre-registered rule was M1 ∧ M2 ∧ M3. M2 failed, so `logic.l` keeps arm A even
though C is both smaller and 33% faster. Recorded rather than quietly adopted, per
the 0.0465 discipline.

Why M2 failed: the char bar assumed the match would replace most of the function
body, but `l-atom?`'s body is dominated by field predicates (`l-any?` over a lambda),
not by destructuring. Destructuring is 4 of ~9 terms.

## What the numbers do establish
- The runtime interpreter costs **7.5M steps and 3.2× wall clock** on this workload;
  the compiled form costs zero interpreter steps. That is the concrete answer to
  "why not `match-case`" — arm B is the reason.
- Arm C beats the manual baseline on time (33%) while being smaller, so a future
  version with a time-based bar or a predicate-inclusive pattern form has a real
  candidate.

## Gates
`V0480-MATCH` reproduces the checksums, the char counts, the B step count and the
M2 rejection. Offline `V0480-ALL-PASS`, TLS `V0480-TLS-ALL-PASS`, self-host fixed
point PASS after removing the `patc.l` require from `boot.l` (it broke the old
oracle binary; the arms now take `patc.l` as a channel file before the logic file).

## Boundaries
- One workload (200k calls over 5 atoms, 2 rules, 2 facts); the 33% figure is
  specific to predicate-heavy terms.
- Arm B's `match-case` has no `else` clause: `else` is not a catch-all there, it
  falls through to `(no-match)`. The arm uses `_`.
- `l-rule?`/`l-fact?` were only pattern-enabled for `l-var?`/`l-atom?`; the other two
  stayed manual in every arm, so the measured saving covers half the target set.
