# dlm v0.0605 — G2 probe retracted, G1 baseline retained (maru_v0.0018)

Base: `dlm_v0.0604`. Validation prereg: `00-prereg-0605.sh`.

## Candidate G2 probe (maru_v0.0018 experimental, retracted)

The G2 segregated free-list candidate was built and probed (512 exact-size
free bins in a raw table outside GC heap, summary bitset, coalescing sweep,
inlined allocate search). Several internal variants were measured as part of
the single-variable G2 investigation; best probe results are recorded in
`out/g2_probe_summary.json`:

| metric | v0017 G1 baseline | G2 probe | prereg outcome |
|---|---|---|---|
| cfgfix wall | 4.829 s best | 5.552 / 5.615 s | P2 <=4.64 **MISS** |
| cfgfix GC / RSS | 100 / 34,468 KB | 100 / 33,576 KB | pass |
| module-M wall | 110.714 s | **164.689 s** | P3 <=100 **MISS** |
| module-M GC / RSS | 1445 / 81,332 KB | 1445 / 76,932 KB | pass |
| profile samples | 114,149 | 162,943 | P4 <=105k **MISS** |
| profile GC % | 52.74% | 66.70% | — |
| allocate samples | 22,671 (19.86%) | 64,961 (39.87%) | P4 <=10k **MISS** |
| sweep samples | (collect 12,167) | 15,647 (9.60%) | allocate+sweep 49.47% >22% **MISS** |
| mark samples | 25,336 | 28,068 | — |

- Candidate correctness probe `out/verify18_g2_probe.log`: semantic cfgfix
  passed; G-BRIF-LOWERING failed only on exact branch-count gate due source
  size (null_pairs 2085/branches 2087 vs v0017 2055/2057) — P1 gate-miss
  disclosed.
- Diagnosis: in this DLM workload most allocations split large coalesced
  free chunks; exact-bin lookup/bitset/unlink/split bookkeeping and enlarged
  retained free span (moduleM free 53.9MB vs 35.8MB) increased allocator
  cost instead of removing it. G2 is retracted; not shipped.

## Final maru_v0.0018 = G1 baseline restored

`gc.l` restored to v0017 G1 (`adaptive-gc-factor 2`, threshold==1 guard);
G2 free-bin code absent; STORE-OOP guard cleanup retained. Runtime `.ll`
sha256 `938120e6…` (identical to v0017), lines 54377; selfhost image0 ==
runtime; `verify_all18.log` `V0018-ALL-SUITES-PASS`, gen 2 fixed point.

## Gates / suite

New `G-MARU0018-G2-RETRACTED` (PASS-WITH-MISS), `G-MARU0018-FINAL-BASE`;
all v0604 gates retained; full `verify_agent.sh` run with
`MARU_ROOT=/research/maru_v0.0018`: rc=0, **2370 s**, `V0605-AGENT-ALL-PASS`
(`out/verify_agent_0605.txt`). Next closed candidates remain G1 threshold
tuning (k=1/cap to remove cfgfix regression), G3 mark prefilter inlining,
and eval/apply double call-frame + context pooling (eval core+frames now
34.10% after G1).
