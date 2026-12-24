# dlm v0.0616 — bridge retraction and negative-control path

Base: `dlm_v0.0615`. Prereg: `00-prereg-0616.sh` (`00-prereg-0616.sha256`).

## Change

`src/dlm/lang_deduce.l`:
- added `:dlretract SENTENCE...`:
  - positive-surface sentence retracts a matching bridge fact from `pv-sfacts`
    and `pv-dl-kfacts`;
  - negative-surface sentence retracts a matching `(not atom)` prohibition from
    `pv-negs` and `pv-dl-knegs`;
  - returns `retracted fact/prohibition`, `absent fact/prohibition`, or
    `abstain none`;
- retraction updates `pv-closed` / `conflict?` semantics and persists via the
  existing `pv-dl-kfacts` / `pv-dl-knegs` save/load hook.

## Observed

- retract asserted fact -> `:dlholds` false; reassert accepted -> true;
- retract prohibition -> conflict clears; assert accepted -> true; then
  re-prohibiting existing atom -> `reject conflict-existing`;
- retract fact then prohibit accepted; assert -> `reject conflict`;
- `:dlretract` absent -> `absent`; unparsable -> `abstain none`;
- fresh-process `:load` preserves retracted facts (holds false), remaining
  prohibition (assert conflict), and allows retracting the persisted
  prohibition afterward (assert accepted);
- existing arity-2/arity-3/negation/bridge/long-input gates preserved.
- Gate `G-DED-LANG-RETRACT PASS`, suite `V0616-AGENT-ALL-PASS`.

## Note

Only targeted gates above were run; full `verify_agent.sh` (~1 h+) was not
rerun.
