# dlm 0.0467 — the utterance log stops duplicating

0.0466 made the closure invariant under refetch; the sentence log still grew by the
number of accepted lines. This release removes the last source of refetch growth.

## Change
`ingest` records a sentence only if the same token sequence is not already in
`pv-sentences`. Everything else is untouched: the closure, prohibitions and guards
are applied exactly as before, so acceptance decisions do not move.

## Results (pre-registered)
    P1 log invariant      refetch: sentences 3 -> 3      HOLDS
    P2 closure invariant  RAW 3 -> 3, UNIQ 3             HOLDS
    P3 other documents    7 sentences after v2_neg (+4)  HOLDS
    P4 persistence        load twice: 7 -> 7             HOLDS
    P5 meaning preserved  holds true, negs 3, guards 1   HOLDS
    P6 prior gates        G-SENT, G-RETRACT-TURN, 0463 sets, 0466 counters, 31 offline gates all pass

## Why deduplication by text is the right key here
The log exists so that state can be rebuilt by replay. Two identical token
sequences rebuild the same state, so a second copy has no effect except cost. The
turn identifier is not part of the key because a turn is a *source label*, not
content: the refetch arrives as `r7` and `r8` and both denote the same sentence.

This does drop the ability to say "this sentence was heard twice". Nothing in the
current gates needs that, and the alternative (recording every arrival) is exactly
the growth being removed. If occurrence counting becomes a requirement, it belongs in
a separate structure with its own gate.

## A fixture mistake worth recording
The persistence test initially saved before loading, overwriting the file the fetch
step had written, so it reported `sentences 0` for both loads and the gate failed.
The fixture now fetches (tag-stripped HTML plus a document containing a prohibition
and a guard), saves, and a second process loads twice — which is also what makes P5
testable: the saved log has to contain the negation and guard lines for their
reconstruction to be asserted.

## Gates
`V0467-IDEM` (8 counters) and `V0467-LOG` (fetch, save, double load). Network suite:
`V0467-TLS-ALL-PASS` (9 blocks). Offline: `V0467-ALL-PASS`, 31 agent gates.

## Boundaries
- Deduplication compares the token sequence, so the same words arriving with
  different whitespace downstream of the tokenizer count as one sentence.
- The log is now a set of utterances; the order of first arrival is preserved and
  replay uses that order.
- No cap on log size: a crawl of distinct documents still grows it linearly.
