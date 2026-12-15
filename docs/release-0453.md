# dlm 0.0453 — typing English into Maru and having DLM learn it

Until 0.0452 the acceptance path required a token list:
`(dlm 'ingest "t1" (list "alice" "can" "read" "report"))`. This release closes the
gap to typed English. Tokenisation, parsing and kernel adjudication all run inside
Maru; no external process, no Lisp `eval`, no string-to-symbol call.

## REPL

    $ ./repl.sh
    alice can read report
    @READ r1 (ingested r1 facts 1 rules 0 atoms 1)
    someone can read budget unless someone is blocked
    @READ r4 (ingested r4 guards 1 atoms 3)
    bob is blocked
    @READ r5 (ingested r5 facts 1 rules 0 atoms 3)

Ctrl-D ends the session and prints the summary plus final state. Each line is
processed when it is complete, so results stream back as the dialogue proceeds —
verified with input paced at 2 s: sentence 1 reported at 0 s, sentence 2 at 2 s,
sentence 3 at 3 s.

## What the reader accepts
One sentence per line, same five forms the language layer already knew: fact,
state, rule, prohibition (`no one can ...`), and guard (`... unless ...`).
Unknown vocabulary is refused with `(abstain none)` rather than absorbed, and a
sentence that contradicts a standing prohibition is refused with
`(reject conflict <atom>)`.

## Surface added
- `(dlm 'read "<english>")` — one sentence from a string, auto turn id `rN`.
- `(dlm 'read-file "<path>")` — one sentence per line from a file.
- `(dlm 'repl)` — line-streaming reader over `/dev/stdin`.

Reader internals live in `src/agent/agent.l`: `ds-chars` / `ds-split` /
`ds-tokens` (space, tab, CR and LF separators), `bytes->lines` for files, and
`repl-loop` for one-line-at-a-time processing.

## Gates
`verify_agent.sh` runs 25 gates, adding G-READ (string path equals token path on
the same sentence, unknown vocabulary abstains, prohibition conflict rejected),
G-READ-FILE (three-line file, and a mixed file where prohibitions and a guard
arrive with the fact — `RF-NEGS 3`, `RF-GUARDS 1`, `RF-BLOCKED ()`), and G-REPL
(4 sentences on stdin, rule reuse, prohibitions). Full suite: `V0453-ALL-PASS`.

## Boundaries
- There is no Lisp reader on stdin; the input language is the five English forms,
  not Maru expressions.
- `repl.sh` re-reads the source files on start, so nothing learned is carried
  between invocations unless `(dlm 'save "<path>")` is used inside a session.
- A line that produces no tokens (blank) is skipped; a line whose words all exist
  but whose pattern matches no form returns `(abstain ...)` and is reported.
- Multi-sentence lines are not split: one line is one utterance.
