# Release 0.0517 — channel single source, falsifiable axiom growth

## Regression fixed (Critical-1)
`verify_tls.sh`, `verify.sh` and `tools/label_via_kernel.py` had their own file lists and were missing
`src/dlm/meta.l` (and others), so `agent.l`'s `meta-diff` call failed to load.

Fix: `channel.lst` is now the single channel list (27 files). `verify_agent.sh`, `verify_tls.sh`,
`verify_lang.sh`, `verify.sh` (both invocations), `repl.sh` and `tools/{bench_synergy,
measure_synergy, measure_synergy2, label_via_kernel}.py` read it. `verify_all.sh` passes:
`V0517-ALL-SUITES-PASS` (agent 69, offline, TLS, lang, secrets, self-host).

## Axiom growth made falsifiable (Critical-2)
`src/agent/test_growth.l` rewritten:
- **Truth is data**: per stage, observed negatives are prohibited (kernel gate) and held-out
  positives/negatives score each admitted candidate.
- **Candidate space**: 7 body shapes × ordered predicate pairs (mixed predicates allowed) over the
  predicates observed so far (stage 0: `parent`; stage 1: `parent` + learned `grandparent`).
- Stage 0 (`grandparent`): 7 candidates, 2 admitted, **1 tie** at the best held-out score 4 →
  adopts `grandparent(X,Z) <- parent(X,Y), parent(Y,Z)`. Closure 9 atoms.
- Stage 1 (`gg` = 3-step): 28 candidates, 9 admitted, **2 ties** at the best score 3; both use the
  newly learned `grandparent` in the body; adopts
  `gg(X,Z) <- parent(X,Y), grandparent(Y,Z)` (body predicates `(parent grandparent)`). Closure 12.
  A parent-only candidate derives only 2-step pairs, which the observed negatives forbid.

## Still open from the GOAL
1. Real web fetch: hostname resolution + SNI + CA chain (current fetch is IP + pinned cert +
   fixed `Host:` header).
2. Feeding fetched prose into the kernel (acceptance boundary is still the 5 templates).
3. The three axes are still measured on separate fixtures; the single web → language → basis →
   scorer pipeline is not wired.
