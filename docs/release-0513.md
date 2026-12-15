# Release 0.0513 — three-way dialogue demo refresh, PNG and README for 0.0513

## Dialogue experiment
`tools/make_png_llm.py` records a scripted REPL session against `deepseek-v4.1-flash-1214`
through `tools/llm_proxy.py`. The scenario now shows the **dialogue-driven improvement loop**:

1. human sentence `alice can read report` → ingested by the kernel.
2. `:ask` free-form (model answers *"Alice may read the report."*) → **abstained** (vocabulary).
3. `:ask` constrained to the token list → `bob can read summary` → **ingested** (model turn `m`).
4. `:round` before any parent facts → model proposes `grandparent:parent,parent` →
   **`reject vacuous`** (no fact yet, the rule adds no atom).
5. human `:observe a b` / `b c` / `c d` → parent facts.
6. `:round` again → the same proposal is **admitted** (`accept 2`), warrant recorded (`tier base`).
7. `no one can write report` (3 prohibitions); `alice can write report` → **rejected** (conflict).
8. `:status` → `facts 3 derived 13 rules 3 negs 3 guards 0 sentences 3 fromModel 1`.

## Artifacts
- `docs/demo/dlm_llm_repl.png` regenerated (59,703 bytes), `docs/demo/llm_session_raw.txt`,
  `docs/demo/llm_session.txt`.
- `tools/make_png_llm.py`: `ROUND-VERDICT` prettify now distinguishes
  `ADMITTED by kernel (accept …)` from `REJECTED by kernel (reject …)`; scenario extended with the
  vacuous→observe→admit beats.

## README.md
Updated to 0.0513: 66 agent gates, V0513 suite names, new sections for the decomposition rule
library (0504), basis axioms + experience (0505), spatial libraries and weights (0506–0510),
proof-search candidate ranker (0511), sum types (0512); gate group table and layout updated; demo
section describes the new rejection→human-evidence→admission loop.

## Verification
Agent 66 gates, `V0513-ALL-PASS` / `-TLS` / `-LANG` / `-SECRETS`, self-host fixed point at
generation 1.
