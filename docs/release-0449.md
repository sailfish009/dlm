# dlm 0.0449 — guards, stratified closure, and stratification rejection

The fifth `deep_sem` form (`X unless Y`) is now accepted on the dialogue path, and
the closure engine moved from positive Horn (`l-close`) to stratified negation
(`n-close`) so that a guard actually suppresses derivation.

## Guard admission
`ingest-dry` recognises `guard` terms, stores them in `pv-sguards`, and reports
`(ingested <turn> guards 1 atoms N)`. `ds-apply-guards` attaches `(not exc)` to
the body of every rule whose head predicate matches the guard head, and the
closure is computed over that rewritten rule set.

    t0  "if someone can read summary then someone can read budget"
    t1  "bob can read summary"
    t2  "someone can read budget unless someone is blocked"
        (dlm 'holds "can" "bob" "read" "budget")   -> true
    t3  "bob is blocked"
        (dlm 'holds "can" "bob" "read" "budget")   -> ()

The same dialogue without t2 keeps the derivation (`GO-EXC true`), so the gate
measures the guard rather than the vocabulary.

## Closure engine
`pv-closed`, the admission trial closure, `sent-closure` and the rule-candidate
closure all route through one helper:

    (define-function pv-closure-with (fs rs)
      (l-nth (n-close fs (ds-apply-guards rs (all-guards) ()) 1000) 1))

`n-close` returns `(status table steps)`; the table is the fact list in the same
shape `l-close` produced, so downstream `atoms-of` / `new-atoms` are unchanged.

## Stratification rejection
`n-close` reports `unstratified` and returns only the base facts, which would
silently erase derivations. Admission now rejects such a turn instead:

    t1 "if someone can read summary then someone can read budget"   -> ingested
    t2 "if someone can read report then someone is blocked"         -> reject unstratified

Stratification is computed per predicate symbol, so a rule headed by `blocked`
cycles with any guarded `can` rule. Order matters: the benign rule is accepted
while it is strata-consistent, and the later rule that closes the cycle is
refused.

## Gates
`verify_agent.sh` runs 19 gates, adding G-GUARD (on/off/reload arms) and
G-UNSTRAT. Full suite: `V0449-ALL-PASS`.

## Boundaries
`ds-guard-of` matches on `l-atom-key`, i.e. predicate **and arguments**, and returns
only the first matching guard. A rule whose head differs in arguments is not
guarded, and a second guard on the same head is ignored. A guard with no matching
rule is stored and has no effect until a rule for that head arrives.
`n-stratified?` is an EDB condition, not a cycle check: a predicate that appears
negatively must never appear as the head of any rule, regardless of whether a
cycle exists. Replay rebuilds `pv-sguards` from stored utterances; a stored guard
whose surface form stops parsing disappears on reload, which G-GUARD would catch
only if the reload arm is re-run against the changed parser.
