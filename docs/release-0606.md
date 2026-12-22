# dlm v0.0606 — maru_v0.0019 C0 structural gates kept + G3 prefilter retracted

Base: `dlm_v0.0605`. Validation prereg: `00-prereg-0606.sh`.

## C0 — structural gate cleanup (kept in maru_v0.0019)

Exact-count snapshots replaced by structural invariants:
- G-BRIF-LOWERING: `BRIF-STRUCTURAL old_triples=0 bad_conds=0
  null_pairs_ge_2000=true` (script also checks reduction and branch
  condition i1 definitions).
- G-LOGIC-NOT-LOWERING (post-prereg cleanup extension disclosed):
  `LOGIC-NOT-STRUCTURAL old=0 valid_new_ge_50=true new_eq_valid=true`.
- G-LITERAL-ALIAS: `LITERAL-ALIAS word_const=0` + upper bounds
  (`ptrtoint_rows<=3000`, `lines<=56000`, `roundtrip_total<=380`), enforced
  inside `tools/audit_addr_call_lowering.py`.
- `G-MARU0019-FINAL-STRUCTURAL` verifies exact snapshot strings absent,
  structural gates present, G1 final runtime sha `938120e6…`, G3 code absent,
  and re-runs `maru_v0.0019/verify.sh` (`V0019-MARU-ALL-PASS`).

## G3 probe (retracted)

Two single-variable implementations of `gc/mark-and-trace` slot prefilter
inlining were measured (`out/g3_probe_summary.json`):
- A (inline slot prefilter): cfgfix 4.843/4.898 s; module-M **111.923 s**
  vs baseline 110.714 s (**PREREG-MISS P2**); profile samples 113,553
  (pred <=112,000 **MISS P3**); mark 24,572 vs 25,336 (3.0% reduction; pred
  <=22,500 **MISS P3**); GC share 51.71% (pass).
- B (`gc/mark-body` helper): cfgfix 5.353/5.211 s, module-M 116.021 s,
  samples 114,219, mark-body 24,437 (worse).
- Diagnosis: mark CPU is dominated by slot scanning/flag memory work rather
  than call overhead; prefilters add checks while removing only ~3% of mark
  samples. G3 retracted; final `maru_v0.0019` restores v0.0017 G1 `gc.l`.

## Final state

`maru_v0.0019`: runtime `.ll` sha `938120e6…` (same G1 baseline v0017/v0018),
lines 54377; `verify_all19.log` `V0019-ALL-SUITES-PASS`, selfhost gen2,
image0==runtime. `out/g3_probe_summary.json` records all misses.
Gates: `G-MARU0019-G3-RETRACTED PASS-WITH-MISS`,
`G-MARU0019-FINAL-STRUCTURAL PASS`, all v0605 gates retained; full
`verify_agent.sh` run with `MARU_ROOT=/research/maru_v0.0019`: rc=0, **2347 s**,
`V0606-AGENT-ALL-PASS` (`out/verify_agent_0606.txt`).
