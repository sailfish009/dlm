# dlm 0.0448 — reverse-order prohibitions, turn retraction, and the rule gate

0.0447 closed the order "prohibition first, fact later". The reverse order left a
contradiction standing: `(dlm 'holds ...)` was true while three prohibitions were
also in force. This release makes that state unrepresentable.

## Reverse-order arrival
A `neg` turn whose prohibitions clash with the existing closure is no longer
absorbed silently. `clash` compares the new prohibition list against `pv-closed`;
`pv-neg-mode` selects the resolution.

    mode 0  reject conflict-existing (atom can (alice write report))
            prohibitions 0, holds true     ; the turn is refused, nothing dangles
    mode 1  revised t1 retracted t0 prohibitions 3 atoms 0
            holds ()                       ; the causing turn is withdrawn

Mode 1 is a revision, not a rejection: `producer` attributes the offending atom
to the recorded utterance whose own closure derives it, `retract-turn` removes
that utterance, and the prohibition is then accepted. The receipt names the
retracted turn.

Neither mode leaves `holds = true` together with a prohibition on the same atom.

## Turn retraction
`(dlm 'retract-turn "<turn>")` removes the utterance from `pv-sentences`, clears
`sentences`, closure and prohibitions, replays the remainder, and reports the
new counts. Sentences after the retracted one survive; the retracted one does
not return on `save`/`load`.

    RT-RET (retracted t1 sentences 1 atoms 1 prohibitions 0)
    RT-AFTER ()      RT-KEPT true

## Rule admission under prohibitions
`admit-rule` already consulted `pv-negs` in 0.0447, but no gate proved it. The
same candidate rule now yields different verdicts:

    prohibition ON : (reject counterexample)
    prohibition OFF: (accept 1)

## Implementation notes
`ingest-dry` is side-effect free on a clash: it returns `(revise <atom> <negs>)`
and lets `ingest-apply` perform the retraction. That keeps the call graph
acyclic (`ingest-dry` cannot call `replay`, which calls `ingest-dry`).

`producer` returns a turn identifier as a string. Maru strings are not pairs, so
the emptiness test is a truth test, not `pair?`.

## Gates
`verify_agent.sh` runs 17 gates, adding G-NEG-ORDER, G-RETRACT-TURN and
G-ADMIT-NEG. Full suite: `V0448-ALL-PASS`.

## Boundaries
Replay is the only record of prohibitions, so a revision that removes a `neg`
utterance also removes the prohibition it established. `producer` attributes an
atom to a single utterance; when two utterances jointly derive it, only the
first is retracted and the clash is re-detected on the next arrival rather than
resolved in one step.
