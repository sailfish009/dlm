# dlm 0.0477 — a still image instead of a GIF, and fewer scripts

## Demo asset
The conversation is now one PNG: `docs/demo/dlm_llm_repl.png` (36 KB, 674×~370),
rendered by `tools/make_png_llm.py` from a real `./repl.sh` session against
`deepseek-v4.1-flash-1017`. README embeds it.

Removed:
- `docs/demo/dlm_llm_repl.gif`, `dlm_repl_demo.gif`, `dlm_repl_demo.mp4`,
  `dlm_repl_demo_poster.png`, `session_transcript.txt`, `llm_session_pretty.txt`
- `tools/make_gif.py`, `tools/make_gif_llm.py` (frame renderers)

Kept: `docs/demo/llm_session_raw.txt` (raw `@@…@@` capture) and
`docs/demo/llm_session.txt` (readable text) — the still is a picture, the text stays
as the record.

## Script consolidation
32 per-version `00-prereg-04xx.sh` files became one `docs/prereg-history.md` (34 KB),
verbatim. The scripts are gone; the pre-registration text is not. `00-prereg.sh`
stays because `run.sh` invokes it, and the current version keeps its own
`00-prereg-0477.sh`.

Nothing that a gate calls was removed — checked by grep over `verify*.sh` and
`run.sh` before deleting.

## Verified
    V0477-ALL-PASS (36 agent gates)   V0477-TLS-ALL-PASS (9 blocks)
    self-host fixed point             PASS (image1 == image0)
    S1–S5 credential gates            PASS

## Boundaries
- The PNG is a recording of a live model call, so it is not reproducible
  bit-for-bit; the automated gate still uses `LLM_MOCK=1`.
- `docs/prereg-history.md` is a record, not an executable; reproducing an old
  pre-registration means copying its block back into a script.
