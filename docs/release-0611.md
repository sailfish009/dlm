# dlm v0.0611 — variable-arity lang_deduce REPL commands (arity-3 integration)

Base: `dlm_v0.0610`. Prereg: `00-prereg-0611.sh`
(`00-prereg-0611.sha256`).

## Change

`src/dlm/lang_deduce.l`:
- added `:dlposn N PRED A1 .. AN SENTENCE...`
- added `:dlsayn N PRED A1 .. AN`
- existing `:dlpos` / `:dlsay` arity-2 commands unchanged.

## Results

- Existing DLM 0568 lang_deduce benchmark unchanged: baseline 2/8,
  one-shot 5/8, deductive 8/8, persisted 8/8, `DEDLANG PASS`.
- Arity-3 give/send benchmark:
  - 5 positives → 2 learned rules (`give` arity3 with optional `really`,
    `send` arity3 with optional `really`)
  - 2 negatives not learned (`abstain none`)
  - 3 positive held-out parses learned exact
  - 2 canonical `:dlsayn 3` generations exact
  - status `(2,5,2,0,1)`
  - fresh-process `:load` persistence exact
- `G-DED-LANG-ARITY3 PASS`, suite marker `V0611-AGENT-ALL-PASS`.

## Files

- `tools/run_ded_lang_arity3.py`
- `out/ded_lang_arity3_audit.json`
- `out/ded_lang_bench_0611.txt`, `out/ded_lang_arity3_0611.txt`
- limit: variable arity is bounded 1..8 in the command parser; arity-3
  benchmark is the small deterministic give/send fixture.
