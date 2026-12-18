# Release 0.0516 — dynamic axiom grid (first version; superseded by 0517's redesign)

Added `ax-rule-ctx`/`ax-grid3-from` in `src/dlm/axioms.l` (grid rebuilt from a predicate list) and a
staged growth fixture `src/agent/test_growth.l` (56 → 84 → 112 → 140 → 168 cells as new predicates
appear).

Review finding (recorded): the fixture only measured grid size. Every stage adopted a rule with the
same body `parent(x,y), parent(y,z)` under four heads (`grandparent`, `sib`, `child`, `gg`) because
the scan started at body predicate k=0 and no observations/prohibitions were supplied. That is
inheritance of names, not a new definition. 0517 replaces the fixture with held-out observations.
