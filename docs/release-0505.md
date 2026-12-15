# Release 0.0505 — decomposition observations become basis axioms (kernel-gated), with experience replay

## Goal
Turn the decomposed slot information into kernel facts, propose **basis axioms** from repeated
observations, admit them only through `admit-rule` (certificate + warrant), reflect the derived
classes in the decomposition library, and measure held-out decomposition accuracy before/after.

## What was built
- `src/dlm/lang/decomp.l`: `*dr-extra*` (kernel-derived class members), `dr-observe` (loose slot
  observation of a sentence → candidate `(kind word)` fillings for words not yet known).
- `src/agent/test_basis.l`: the full loop.

## Measured (`G-BASIS`)

Vocabulary starts reduced: user = {alice, bob}, act = {read}, res = {report, summary}, state = {}.
Training sentences (human-accepted observations): `carol can write budget`, `carol is blocked`,
`bob can read archive`.

1. **Observation** → `((user carol) (act write) (res budget) (state blocked) (res archive))`.
2. **Candidate basis axioms** (one per class): `K(X) :- in_slot(K, X)`.
   - admitted: user (accept 1), act (accept 1), res (accept 2), state (accept 1)
   - warrant: 4 entries, tiers `(base base base base)`
   - derived atoms: `user(carol) act(write) res(budget) res(archive) state(blocked)`
3. **Held-out sentences** (carol can read report / alice can write budget / bob is blocked /
   carol can read archive):
   - before learning: **0 / 4** accepted
   - after learning: **4 / 4** accepted (kinds `(fact fact state fact)`)
   - negative controls (`zoe can read report`, trailing token): **0** accepted both before and after
4. **Counterexample path**: a noisy observation `budget can read report` would propose `user(budget)`;
   with `user(budget)` prohibited, `admit-rule` returns `(reject counterexample)` and no warrant is
   written (warrant count stays 0).
5. **Retraction**: after admission, derived `user` atoms = 1; removing the `carol` observation fact
   → 0, and held-out acceptance drops back to 0.
6. **Experience log + replay**: log = `(obs obs obs ax ax ax ax)` (7 entries);
   replaying the log from a fresh kernel restores held-out 4/4 and closure 10 atoms.

## Gates
Agent suite 59 → 60 (`G-BASIS`). `V0505-ALL-PASS`, `V0505-TLS-ALL-PASS`, `V0505-LANG-ALL-PASS`,
`V0505-SECRETS-ALL-PASS`, self-host fixed point at generation 1.
