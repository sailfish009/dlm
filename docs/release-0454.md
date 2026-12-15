# dlm 0.0454 — session control from the English REPL

0.0453 let sentences in but left the session knobs behind Lisp expressions. A line
whose first token starts with `:` is now a command; every other line is still a
sentence. Commands never modify the learnt state.

    $ ./repl.sh
    alice can write report
    @@READ r1 (ingested r1 facts 1 rules 0 atoms 1)@@
    :revise on
    @@CMD (revise 1)@@
    no one can write report
    @@READ r2 (revised r2 retracted r1 prohibitions 3 atoms 0)@@
    :status
    @@CMD (status facts 0 derived 0 rules 2 negs 3 guards 0 sentences 1)@@
    :nope
    @@CMD (unknown :nope)@@
    :quit
    @@CMD (quit 1)@@
    @@REPL (repl sentences 2 ok 2 other 0 commands 5 atoms 0)@@

## Commands
| command | effect |
|---|---|
| `:revise on\|off` | reverse-order prohibitions: revise (withdraw the causing turn) or reject |
| `:gate on\|off` | whether dialogue prohibitions block later facts |
| `:save <path>` | write pairs, admitted rules and the sentence log |
| `:load <path>` | clear and replay the sentence log |
| `:status` | facts / derived / rules / prohibitions / guards / sentences |
| `:help` | command list |
| `:quit` | stop reading; remaining lines are not processed |

An unrecognised `:` line returns `(unknown <token>)` and is counted as a command,
so it cannot be mistaken for a learnt sentence.

## Counters
The session summary separates the two kinds of line:
`(repl sentences N ok K other M commands C atoms A)`. A command does not inflate
the sentence count, and `ok` counts `ingested` plus `revised`.

## Gates
`verify_agent.sh` runs 28 gates, adding G-CMD (`:revise`/`:gate`/`:status`/
`:help`/unknown), G-CMD-PERSIST (`:save` then `:load` restores 2 sentences and 3
prohibitions) and G-CMD-QUIT (the line after `:quit` is not processed). Full
suite: `V0454-ALL-PASS`.

## Boundaries
- Commands are matched on the whole first token; abbreviations are not accepted.
- `:save` writes paths relative to the repository root; there is no notion of a
  session directory.
- `pv-sguards` and `pv-negs` are derived state and are rebuilt from the log on
  `:load`, so a stored guard whose wording stops parsing disappears on reload.
- `:revise`/`:gate` affect the current process only; they are not persisted.
