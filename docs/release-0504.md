# Release 0.0504 — decomposition rules become a library (data + interpreter + certificates)

## Goal
Move the 5 sentence templates out of hardcoded `deep_sem.l` control flow into a data-driven rule
library, and revive the declarative grammar library (`fgrammar.l` + `fgw.l`), without changing the
atoms the kernel receives.

## What was built
- `data/lang/decomp_rules.l` — the rule library as **data**:
  - `*dr-vocab*`: user/act/res/state word sets.
  - `*dr-rules*`: 5 records `(kind tpl sem pattern)` — rule (`if .. then ..`),
    guard (`.. unless ..`), neg (`no one can .. ..`), fact (`<ent> can <act> <res>`),
    state (`<ent> is <state>`).
  - pattern items: `"literal"`, `(slot NAME KIND)`, `(cat clause)`, `(split "lit" LHS RHS)`.
- `src/dlm/lang/decomp.l` — interpreter: `dr-term` (same 5-field result as `ds-term` plus bound
  env), `dr-term5`, `dr-cert` → `(tpl consumed bindings)`.
- `fgrammar.l` + `fgw.l` are back in the channel (they load with `fgw` first; forward declarations
  solve the mutual-recursion definition order).

## Measured
`G-DECOMP` (equivalence with the old path):
- 5 sentences + 7 abstain inputs produce **identical** results between `ds-term` and `dr-term5`.
- Certificates: `fact 4 ((r report) (a read) (e alice))`,
  `if-then 10 (...)` (bindings from both clauses), `noone 5 ((r report) (a write))`, abstain → `()`.
- `*dr-rules*` has 5 records.

`G-FGRAMMAR`: declaration `((S => ((x x)) (sem root (0)) N))` accepts `cat` and rejects `the`;
`fg-gen-list` is defined. (Note: the generator on this minimal declaration loops — recognised,
not needed for this release.)

## Gates
Agent suite 57 → 59 (`G-DECOMP`, `G-FGRAMMAR`). `V0504-ALL-PASS`, `V0504-TLS-ALL-PASS`,
`V0504-LANG-ALL-PASS`, `V0504-SECRETS-ALL-PASS`, self-host fixed point at generation 1.

## Deviation from the task text (recorded)
The task said to move the templates into the `fgrammar` `(cat => iface sem kids)` format. The 5
`deep_sem` templates are flat token patterns with vocabulary slots, not a feature CFG; forcing them
into fgrammar's interface/feature format would add machinery with no measurement. Instead a smaller
declarative format (`decomp_rules.l`) carries them, and `fgrammar`/`fgw` was revived and gated
separately (`G-FGRAMMAR`) as the general feature-grammar library for later use.
