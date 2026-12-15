# dlm 0.0463 — atom-set identity, not just three queries

0.0462 checked that three facts were derivable after stripping markup. That is a
necessary condition; this release compares the closure atom sets themselves.

## Method
Four independent processes, one document (`v2_html.txt`):

    A  fetch with tag stripping        -> (pv-closed)
    B  the same three sentences typed  -> (pv-closed)
    C  the same three, in reverse      -> (pv-closed)
    D  fetch without stripping         -> (pv-closed)

The gate parses each atom list, sorts the atoms and compares sets.

## Result
    0463 |A(strip)=3 |B(direct)=3 |C(reversed)=3 |D(raw)=0

    P1 identity       A == B                            HOLDS
    P2 cardinality    |A| == |B| == 3                   HOLDS
    P3 control        |D| == 0                          HOLDS
    P4 order-free     C == A                            HOLDS
    V0463-ATOMS PASS

The atoms agree element for element:

    (atom can (carol read budget)) (atom can (bob read archive)) (atom can (alice read summary))

## Why this is stronger than 0.0462
Three queries can be satisfied by a superset or by an accidentally equivalent
state; a set comparison cannot. It also removes two confounders: the fact identifiers
(`rN/f0` from the network path versus `tN/f0` from the typed path) never enter the
closure, and the ingestion order is shown to be irrelevant (C equals A).

## Gates
`V0463-ATOMS` runs last among the network blocks and asserts all four conditions
independently, so a failure names which property broke. Offline suite unchanged:
`V0463-ALL-PASS`, 31 agent gates.

## Boundaries
- The document is one HTML file with three `<li>` sentences; the claim is about this
  shape, not about HTML in general.
- The closure is compared after a fixed ingestion order in A and B; only C varies the
  order, and only for the typed path.
- Blank-after-strip lines and HTTP headers are excluded from both sides, which is
  what makes the comparison meaningful rather than trivially equal at 0.
