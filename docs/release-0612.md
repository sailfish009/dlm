# dlm v0.0612 — negated surface language rules (`:dlnotn` / `:dlnsayn`)

Base: `dlm_v0.0611`. Prereg: `00-prereg-0612.sh`
(`00-prereg-0612.sha256`).

## Change

`src/dlm/lang_deduce.l`:
- separate negative-surface rule state (`pv-dl-nrules`, `pv-dl-npos`);
- `:dlnotn N PRED A1..AN SENTENCE...` learns/GG-generalizes negated
  surface patterns (e.g., `does not give` / `really does not give`);
- `:dlnsayn N PRED A1..AN` generates negated surface forms;
- `:dlparse` checks negative rules after positive rules and returns
  `learned not:PRED:A1:..`; positive-rule behavior unchanged;
- negative rule state included in `:save`/`:load`.

## Observed

- Arity-2 DLM 0568 benchmark unchanged: 2/8, 5/8, 8/8, persisted 8/8.
- Arity-3 positive give/send benchmark unchanged (PASS).
- Negation arity-3 benchmark:
  - 4 negative observations -> 2 negated rules (give/send with optional
    `really`)
  - held-out negated parse 3/3 exact `learned not:...`
  - wrong-preposition negative abstain; positive surface for negative-only
    training abstain
  - `:dlnsayn 3` canonical generation 2/2
  - fresh-process `:load` persistence exact
- `G-DED-LANG-NEG PASS`, suite marker `V0612-AGENT-ALL-PASS`.

## Files

- `tools/run_ded_lang_negation.py`
- `out/ded_lang_neg_audit.json`, `out/ded_lang_neg_0612.txt`
- limit: negative-surface patterns are separate from the positive rule table
  and are language-layer rules; kernel prohibition admission remains a
  separate DLM agent path.
