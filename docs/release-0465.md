# dlm 0.0465 — the dedupe was reverted: the counters were multisets

## What was attempted
`atoms-of` (`src/agent/agent.l`) was changed to skip atoms already present, so that
a refetch would not grow the closure list. The change did what it claimed:

    RAW (pv-closed)   1st fetch 3  2nd fetch 3     (was 3 → 6)
    UNIQ              3            3
    sentences         3            6               (unchanged policy)

## Why it was reverted
The pre-registration for this version (`00-prereg-0465.sh`, P4) said that if any
earlier gate's verdict changed, the representation change had altered observable
behaviour and the approach was to be withdrawn. It changed:

    @@A-MIXED (https bytes 207 lines 6 ok 2 other 4 atoms 6)@@   before
    @@A-MIXED (https bytes 207 lines 6 ok 2 other 4 atoms 4)@@   after

The `atoms` field in every ingestion summary is `(l-len (pv-closed))`, i.e. the
length of the closure **list**, and that list had been carrying duplicates. The
mixed document reuses two atoms already present from the vocabulary document, so the
old counter reported 6 where the set has 4 distinct members.

So the failure is not a semantic regression — it is the exposure of a counting
error in 0.0460/0.0461. The numbers in those releases' `atoms` columns are multiset
counts, not cardinalities. That correction is recorded here; the code is reverted so
that this version does not silently start reporting different numbers inside gates
that were registered with the old ones.

## What is now known
- Refetch inflates the closure list by the number of accepted atoms (0.0464).
- The closure's distinct content is unchanged (0.0464 UNIQ, 0.0463 set identity).
- Every `atoms` figure in 0.0460/0.0461 counts occurrences, not distinct atoms;
  `A-MIXED atoms 4` is the cardinality and `6` was the multiset size.

## Next
0.0466 should register the corrected expectations *first* (all gates re-expressed in
terms of distinct atoms), then apply the dedupe, then assert both the corrected
counters and the unchanged set identity. Reverting here keeps the tree's gates
self-consistent in the meantime.

## State
`V0465-TLS-ALL-PASS` (7 network gates), `V0465-ALL-PASS` (31 agent gates).
