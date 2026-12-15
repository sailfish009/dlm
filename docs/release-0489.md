# Release 0.0489 — validator single-sourcing, boundary crash closed

## Trigger
The 0488 duplication audit (`docs/AUDIT-duplication.md`) found three rule validators of
different strength. `bd-rule?` (boundary, 0.0487) checked only "car is `rule`, cdr non-empty,
head is a 3-list", so it accepted a rule whose body is the integer 5. `admit-rule` then reached
the closure with a non-list body and the process died:

    (admit-rule (rule (atom can (alice write report)) 5))   → SIGSEGV, rc 139

That is the exact defect class 0.0487 existed to close, reachable from the command boundary.

## Changes
1. `src/dlm/boundary.l` — `bd-list?`, `bd-atom?`, `bd-rule?` are now **delegations** to
   `l-list?`, `l-atom?`, `l-rule?`. `boundary.l` loads after `logic.l`, so this is legal and
   the tree keeps one validator per shape.
2. `src/agent/agent.l` — the `admit-rule` entry guard uses `l-rule?` rather than the weaker
   boundary predicate.
3. `src/dlm/neg.l` — removed `n-rule?` (0 callers; its only difference from `l-rule?` was
   allowing `(not atom)` body literals, which nothing exercises).

## Effect
    (admit-rule <rule with body 5>)  → (rejected type), process alive
    (dlm 'observe 'notalist)         → (rejected observation)
    (meta-lg 1 2)                    → (rejected type)

Six probes now return identical verdicts from the boundary and the core:

| probe | `l-*` | `bd-*` |
|---|---|---|
| well-formed rule | true | true |
| rule with body 5 | () | () |
| rule with atom-less head | () | () |
| proper list | true | true |
| improper list `(1 . 2)` | () | () |
| atom with non-term arg | () | () |

Before 0.0489 the last three disagreed in the boundary's favour (it accepted them).

## Gates
- New `G-DUP`: the six agreements, `(rejected type)` for the malformed rule, and process survival
  in the same run. Agent suite 45 → 46 gates.
- `G-COMPACT` rebased from the 0.0472 tree to the 0.0488 tree. Its purpose is "the compactify
  tool did not churn files unintentionally", and a baseline nineteen versions stale could not
  express that. The new form asserts `proof.l` is byte-identical to 0.0488 and `neg.l` differs by
  exactly four deleted lines containing `n-rule?` and zero added lines. **This is a criterion
  change, disclosed here**: the old form pinned `changed_lines=1` against 0.0472, which any
  intentional later edit must violate.
- `V0489-ALL-PASS`, `V0489-TLS-ALL-PASS`, `V0489-SECRETS-ALL-PASS`, self-host fixed point at
  generation 1.

## Self-inflicted defects during this release (recorded, not erased)
- D1: the first `G-COMPACT` edit replaced the region between `# G-COMPACT:` and
  `# G-ADMIT / G-RETRACT`, which also contained ten other gates. `verify_agent.sh` still exited 0
  and the suite printed `V0489-AGENT-ALL-PASS` with 35 gates instead of 45. Only an explicit
  gate-name diff against 0.0488 caught it. Restored.
- D2: the restore in turn dropped the new `G-DUP` block (it sat inside the replaced region).
  Caught the same way — gate count equal to 0.0488's despite adding a gate. Restored; the check
  used from then on is set-difference of gate names, not the total.

Lesson: a gate suite that exits 0 after losing gates needs a **name-level invariant**, not a
pass/fail bit. A count is not enough either, since one gate gained and one lost cancels.

## Left open (unchanged from the audit)
- `p-close` returns a bare table while `n-close`/`l-close` return `(status table steps)`. All
  three agree on content (probe lengths 5/5/5); the split is an API inconsistency, low risk.
- Three `append` implementations exist for load-order reasons (`patc.l` loads before `logic.l`).
- `audit?` is still a reporter, not wired into `admit-rule`.
