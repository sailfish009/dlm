# dlm 0.0476 — a model joins the conversation, in English

The English REPL (0.0453–0.0454) accepted typed sentences. This release adds `:ask`, which
sends a prompt to the local LLM proxy and feeds the **reply** through the same parser and
kernel as a typed sentence. The model is a participant, not an oracle.

## Path
    :ask <prompt text>  -> mb-tls / proxy llm-ask -> reply text
                        -> str-lines -> ingest-lines -> ds-tokens -> kernel

`rb->string` copies the reply buffer into a Maru string one byte at a time (the `<data>` copy
rule from 0.0455 still applies); `words->string` rebuilds the prompt from the already-tokenised
command line.

## Recorded session (`docs/demo/llm_session_pretty.txt`)
Model `deepseek-v4.1-flash-1017`, via `tools/llm_proxy.py`:

    alice can read report                     -> ingested (facts 1, atoms 1)
    :ask In one short English sentence, state that alice may read the report.
      model: Alice may read the report.       -> abstained (not in the vocabulary)
    :ask ... using only these tokens: bob can read summary
      model: bob can read summary             -> ingested (facts 1, atoms 2)
    no one can write report                   -> ingested (prohibitions 3)
    alice can write report                    -> REJECTED conflict (atom can (alice write report))

The interesting line is the second one: a fluent, correct English sentence is **refused**,
because the reader requires exact vocabulary — `Alice` and the article are not terms. The same
model, given the token list, produces an admissible sentence. No special path exists for model
output; it is judged like anything else.

## Demo asset
`docs/demo/dlm_llm_repl.gif` (135 KB, 15 frames, 674×318) is rendered by
`tools/make_gif_llm.py`, which runs the real `./repl.sh` in a pty and prettifies the
`@@…@@` protocol for display only; the raw capture is kept in `llm_session_raw.txt`.
README.md embeds it with a short explanation.

## Gates
- `G-ASK` (mock LLM, offline): the reply enters ingestion and an out-of-vocabulary reply
  abstains without touching the sentence log — `(read 1 ok 0 other 1 atoms 0)`, `ASK-N 0`.
- Full suite: `V0476-ALL-PASS` (36 agent gates), `V0476-TLS-ALL-PASS`, self-host fixed point PASS.

## Boundaries
- The GIF is a recording of a real model call and is therefore **not deterministic**; the
  automated gate uses `LLM_MOCK=1`. Reproducing the GIF needs `/research/models.json`, network
  and the proxy.
- `:ask` joins the remaining tokens with spaces, so the prompt cannot contain newlines.
- The reply is ingested line by line; a multi-sentence reply yields one line, one verdict.
