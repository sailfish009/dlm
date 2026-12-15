# dlm 0.0466 — dedupe applied after correcting the counters

0.0465 tried to stop refetch growth by deduplicating atoms and was reverted because
gate values changed. The real defect was the definition: every `atoms` figure in
0.0460/0.0461 counted **occurrences**, not distinct atoms. This release fixes the
definition first, then applies the change.

## Order of work
1. Pre-register the corrected expectations for every affected block
   (`00-prereg-0466.sh`), computed by hand from the corpora.
2. Change `atoms-of` to skip atoms already present.
3. Run all gates: the corrected counters, the unchanged `ok`/`other` values, and the
   set-identity gate from 0.0463.

## Results
    counter corrections (cardinality replaces multiset size)
    0460 corpus : A-VOCAB 4, A-PROSE 4, A-HTML 4, A-MIXED 6 -> 4
    0461 corpus : B-VOCAB 5, B-PROSE 5, B-HTML 5, B-MIXED 8 -> 5,
                  B-ONELINE 8 -> 5, B-NEG 10 -> 7
    0462 block  : S-VOCAB-STRIP 8 -> 5
    0464 block  : RAW 6 -> 3 on the second fetch (no growth)

    P1 counter consistency   all values as pre-computed        HOLDS
    P2 set semantics         A == B == C (3 atoms), D == 0     HOLDS
    P3 acceptance unchanged  ok/other identical everywhere     HOLDS
    P4 offline suite         31 agent gates                    HOLDS

`V0466-TLS-ALL-PASS`, `V0466-ALL-PASS`.

## A defect in my own pre-registration
The enumeration listed thirteen values and omitted the 0462 block's
`S-VOCAB-STRIP atoms`, which moved 8 → 5 (the three recovered facts, `bob is
blocked`, and the atom the rule derives from `bob can read archive`). The gate failed
on exactly that omission. The value was corrected and the omission recorded in
`00-prereg-0466.sh` as D1 rather than edited away.

## What changed in behaviour
Only the reporting of `atoms`, and the closure list's size: refetching a document no
longer lengthens `pv-closed`. The acceptance decisions (`ok`, `other`), the atom set,
and the derivation behaviour are untouched — which is what the 0.0463 set-identity
gate continues to assert.

The utterance log still grows by the number of accepted lines on every fetch; that is
unchanged and now the only remaining source of refetch growth.
