# dlm v0.0622 — Maru S-expression structure learning in the DLM REPL

Base: `dlm_v0.0621` (default runtime `maru_v0.0027`). Prereg:
`00-prereg-0622.sh` (`00-prereg-0622.sha256`). Gate:
`G-MARU-STRUCT-LEARN`; suite `V0622-AGENT-ALL-PASS`.

## Goal

Extend DLM from flat token n-gram learning (v0.0620) to generic Maru
S-expression structure knowledge inside the DLM REPL:

- iterative stack parser over generic token streams;
- learned form head/arity distributions, `define-function` arities,
  top-level skeleton templates, and atom vocabulary;
- `:mslingest`, `:msleval`, `:mslgen`, `:mslretract`, `:mslstatus`,
  `:mslreset`; `:save`/`:load` persistence;
- no Python learning, no hand-written answer templates. Python only drives
  REPL stdin, runs fresh-Maru parse oracle, and computes independent metrics.

## Observed

- Ingest train corpus: 14 files, 117 top-level forms, 136 heads,
  38 function definitions, 106 skeleton templates, 210 atoms.
- Heldout form head-arity prediction (`:msleval`, 4 heldout files):
  - forms 74, seen 53, unseen 21
  - learned majority-arity correct **38/53**
  - global-majority baseline **26/53**
  - matches independent Python computation exactly.
- Generation (`:mslgen 10`): 10 forms, fresh Maru parse rc0 **10/10**,
  observed head/arity structural validity **10/10** vs v0620 token-model
  baseline **2/5**, novelty vs train token sequences **10/10**.
- Retraction (`:mslretract emit`): seen 53→42, correct 38→27, unseen 21→32;
  persists through save/load.
- Persistence (`:load`): heldout eval and status parity with learned state.
- Reset: eval seen 0 and generation abstains `no-model`.
- Gate: `G-MARU-STRUCT-LEARN PASS`; suite `V0622-AGENT-ALL-PASS`.

## Notes / limits

- Structure knowledge is frequency/template based; it does not yet validate
  runtime types or evaluation results.
- The parser treats parentheses as list delimiters; delimiter punctuation
  tokens are excluded from generated atoms and template heads.
- Full historical `verify.sh` was not rerun; targeted gate only.
