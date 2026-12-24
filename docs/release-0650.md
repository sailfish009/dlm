# dlm v0.0650 — learned number words in REPL Maru code template induction

Base: `dlm_v0.0649` parameterized Maru code template induction; runtime
`maru_v0.0027`. Prereg: `00-prereg-0650.sh`
(`00-prereg-0650.sha256`). Gate: `G-DLM-NUMWORD-TEMPLATE`; suite
`V0650-AGENT-ALL-PASS`.

## What was built

- New REPL command `:dualnumlearn PATH` ingests word->digit lexical
  observations (`one..ten`) into a learned table; no number-word map is
  hardcoded in the module.
- `dual-extract-number`, template pattern and cue extraction consult this
  learned map; number words become `<NUM>` slots like digit tokens.
- Number-word table persists with templates/session via `:save`/`:load`.

## Observed

- Session A fresh REPL:
  - `:dualnumlearn` → `rows|10|words|10`;
  - `:dualtemplearn` → `rows|9|templates|3`;
  - word-number requests:
    - `add seven to a number` → `add7` `(+ x 7)`, worker `12,17`;
    - `subtract five from a number` → `sub5` `(- x 5)`, worker `5,3`;
    - `multiply a number by nine` → `mul9` `(* x 9)`, worker `27,18`;
  - digit request `add 4 to a number` → `add4` `(+ x 4)`, worker `10,6`;
  - literal `put a value at the front of a list` → `mll-tok-push` worker exact;
  - all support positive; saved state contains number-word/template tables.
- Session B fresh `:load state` only (no numlearn/templearn/codelearn):
  - `add ten to a number` → `add10`, `subtract six` → `sub6`,
    `multiply by eight` → `mul8`, all worker exact;
- Session C control with templates but no number words:
  - `add seven to a number` → `none|0|`.
- Gate: `G-DLM-NUMWORD-TEMPLATE PASS`; suite `V0650-AGENT-ALL-PASS`.

## Limits

- Number-word lexicon is learned from supplied lexical observations
  (`data/maru_number_words.tsv` one..ten), not induced from raw text.
- Templates still handle one numeric slot; multi-slot, string/list literal
  and broader grammar templates remain future work.
