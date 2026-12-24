# dlm v0.0613 — bridge learned language to kernel facts/prohibitions

Base: `dlm_v0.0612`. Prereg: `00-prereg-0613.sh`
(`00-prereg-0613.sha256`).

## Change

`src/dlm/lang_deduce.l`:
- `:dlassert SENTENCE...` parses a learned positive rule and inserts the atom as
  a kernel fact unless prohibited.
- `:dlprohibit SENTENCE...` parses a learned negative-surface rule and inserts a
  kernel prohibition `(not atom)` unless the atom is already in closure.
- `:dlholds PRED A1..AN` query closure with prohibitions.
- bridge facts/prohibitions are saved/loaded via `pv-dl-kfacts`/`pv-dl-knegs`
  and restored by an `*extra-after-load*` hook.

## Observed

- Existing arity-2/arity-3/negation language benchmarks unchanged.
- Bridge benchmark:
  - positive assertion accepted for `give alice book bob`;
  - prohibited atom assertion rejected (`conflict`);
  - negative-surface prohibition accepted for `give erin metal frank`;
  - conflicting prohibition for existing closure atom rejected;
  - `:dlholds` returns true/false/true as expected;
  - fresh-process `:load` preserves facts and prohibitions; conflict rejection
    persists.
- `G-DED-LANG-BRIDGE PASS`, `V0613-AGENT-ALL-PASS`.

## Files

- `tools/run_ded_lang_kernel_bridge.py`
- `out/ded_lang_bridge_audit.json`, `out/ded_lang_bridge_0613.txt`
- limit: arity-3 learned language atoms are now bridged to facts/prohibitions;
  general agent dialogue sentence replay remains separate.
