# dlm 0.0464 — refetching the same document: idempotent in meaning, not in structure

A crawler visits the same page twice. This release measures what that does to the
basis, separating semantic content from the shape of the data structures.

## Result (pre-registered)
Same session, `v2_html.txt` fetched twice with tag stripping, then a second document.

    fetch       RAW (pv-closed)  UNIQ  sentences
    1st                  3          3          3
    2nd                  6          3          6
    then v2_neg          -          5         10

    P1 semantic invariance   UNIQ 3 == 3                       HOLDS
    P2 structural growth     RAW 3 -> 6 (delta = 3)            HOLDS
    P3 log growth            sentences 3 -> 6 (delta = 3)      HOLDS
    P4 no interference       UNIQ 3 -> 5 after v2_neg (+2)     HOLDS

## What this means
The deductive content is idempotent: the distinct atom set after two fetches is
identical to the set after one. The containers are not: `atoms-of` maps each stored
fact to its atom without deduplicating (`src/agent/agent.l:23`), so the closure list
doubles, and the utterance log doubles with it.

For a single document this is only waste. For a crawl it is a leak: every refetch
adds a copy of every accepted line to both structures, and `pv-closed` is rebuilt
from the full fact list on every query.

## Not fixed here
The pre-registration explicitly left P2/P3 as predictions to be reported whether or
not they held, and they held. A fix (dedupe in `atoms-of`, or refuse to record an
utterance whose text was already recorded under the same document) changes the
closure representation that 0.0455–0.0463 gates assert on, so it belongs in its own
version with its own gates rather than being slipped in here.

## Gates
`V0464-IDEM` asserts the seven counters exactly. Offline suite unchanged:
`V0464-ALL-PASS`, 31 agent gates.

## Boundaries
- One document pair, one vocabulary; the growth factor (2x) follows from two fetches
  of three accepted lines.
- The measurement is within a single session; cross-session behaviour on `:save` /
  `:load` is a separate question because the log is replayed there.
- `UNIQ` is computed in Lisp with a linear membership test, which is fine at this
  size and quadratic in general.
