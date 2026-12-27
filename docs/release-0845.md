# DLM v0.0845 — cumulative S1↔DLM dialogue time-series journal

Base `dlm_v0.0844` untouched; no grammar changes in v0.0845; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors` in tree.

## Append-only journal

`data/dialogue_timeseries_0845.jsonl` is an append-only JSONL time series (24 records at gate time) with strictly increasing `seq`:
- 10 historical natural Turing audits (v0824–v0843);
- 5 historical structured S1↔DLM interaction records (v0836/v0837/v0838/v0840/v0841);
- natural dialogue battery checkpoints (v0824, v0828, v0833, v0840, v0843, v0845);
- **3 new live S1↔DLM Horn dialogue rounds** (v0845);
- natural battery observation at v0845.

## New live dialogue rounds (same 12 Horn tasks, growing verified-rule library)

| round | first-attempt correct | recovered via DLM feedback | final sound | mean kernel checks | unique verified rules |
|---|---|---|---|---|---|
| 1 | 4/12 | 8 | 12/12 | 2.333 | 0 → 11 |
| 2 | 8/12 | 4 | 12/12 | 1.417 | 11 → 11 |
| 3 | 8/12 | 4 | 12/12 | 1.417 | 11 → 11 |

- Round 1→2 shows a real dialogue-memory gain: S1's first-attempt correct doubles from 4/12 to 8/12 and mean kernel checks drop from 2.333 to 1.417 after verified rule structures are added to the shared library and included in S1's prompt.
- Round 2→3 plateaus (8/12, 1.417): the current 72.9M model does not improve further from the same library; all errors still recover via DLM counterexample feedback, final 12/12 each round.
- Prereg deviation disclosed: prereg stated `library_end=12`, but the deduplicated unique canonical rule-set library has **11** entries because two of the 12 tasks share the same canonical rule text (`sibling_shared_parent` and `sibling_relation`). Accepted tasks remain 12/12; gate checks `library_end>=11` + `final_sound==12` and documents this deviation.

## Natural dialogue battery time series

v0.0824 2/11 → v0.0828 3/11 → v0.0833 3/11 → v0.0840 3/11 → v0.0843 10/11 → v0.0845 10/11. The late jump comes from v0842/v0843 targeted repairs; v0845 has no grammar change and confirms the plateau at 10/11 (remaining failure: `lose track of time` clock trigger).

## Open-ended Turing history

All 10 recorded qwen4-max runs remain `machine`, `pass_human=false`; best v0.0833 human 3 / coherence 4; latest v0.0843 human 2 / coherence 3. No Turing pass yet.

## Gate `G-DLM-DIALOGUE-TIMESERIES-0845`: 12/12 PASS

Checks ledger exists/JSON/seq strict, 3 Horn rounds, final_sound 12 each, library unique rules >=11, battery history >=5, Turing history >=8, structured history >=4, manifest hashes, no weights, base grammar unchanged. Suite `V0845-AGENT-ALL-PASS`. Ledger SHA-256 `8b45fddc34469f6c54de24b9136ca5539fec50b3d4c787a7e2c9f0b1b97b24dc`; manifest `b7fc5cbb04997ece4de8898b400aaf50f04f2209851b174a0c0355a943689d41`.

## Reproduce / append

```bash
cd /research/dlm_v0.0845
./verify.sh                 # deterministic --check of existing ledger
python3 tools/run_dialogue_timeseries_0845.py --append  # append 3 new dialogue rounds + battery
```

Still no DLM behavior edit; this is cumulative observation of how dialogue and feedback proceed.
