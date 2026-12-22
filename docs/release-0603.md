# dlm v0.0603 — Maru v0.0016 literal-alias validation + native PC profile gate

Base: `dlm_v0.0602`. Prereg/validation record: `00-prereg-0603.sh` (written
after the prereg-0016 build and profile collection, before 0603 gate run;
fixed values are validation targets from prereg-0016 and recorded diagnostic
data; profile is diagnostic, not a new hypothesis threshold).

## Track 1 validation — maru_v0.0016 compiler reverse-reflection

`tools/audit_maru0016_alias.py` independently scans
`/research/maru_v0.0016/runtime/maru-socket.ll` and selfhost
`out/selfhost16_image0.ll`:
```
MARU0016-ALIAS runtime lines=54351 ptrtoint_rows=2527 word_const=0 roundtrip_total=356 bitcast_rows=17
MARU0016-ALIAS image0 lines=54351 ptrtoint_rows=2527 word_const=0 roundtrip_total=356
G-MARU0016-LITERAL-ALIAS PASS
```
- Prior v0.0015 values: lines 57972, ptrtoint rows 6148, word_const
  roundtrips 3614, total 3977, bitcast 17.
- Reduction 3621 ptrtoint rows, 3621 lines, word_const 3614 -> 0; remaining
  total 356 (word_reg 111, i1 233, i8 12) is not literal-driven.
- Selfhost image0 (seed-generated, not DLM-post-rewritten) equals runtime
  `.ll` byte-for-byte and has identical metrics; `verify_all16.log` records
  `V0016-ALL-SUITES-PASS`, fixed point generation 2.
- Gate `G-MARU0016-LITERAL-ALIAS`, `G-MARU0016-SELFHOST`.

## Track 2 diagnostic — native PC profile of module-M workload

Maru v0.0016 profiling runtime `out/maru-socket-nprof` (native SIGPROF
1000us sampler, `tools/native_profiler.c`, `tools/build_native_profiler.sh`)
ran DLM 0602 `ir_improve_roundtrip_module_m` workload: 250s wall, 245,656
samples; sample binary `out/native_samples_module_m.bin`; cumulative Lisp
profile `out/profile_module_m.txt`; summary `out/profile_module_m_analysis.txt`.
`tools/summarize_native_profile.py` recomputes:
```
PROFILE-NATIVE total_samples 245656 interval_us 1000
PROFILE-CAT GC 189433 77.11pct
PROFILE-CAT eval_core_and_frames 40908 16.65pct
PROFILE-CAT primitive_eval_stubs 12261 4.99pct
PROFILE-CAT io_and_memset 2227 0.91pct
PROFILE-TOP m_gc/mark-and-trace.code 136025 55.37pct
PROFILE-TOP m_gc/allocate.code 53401 21.74pct
PROFILE-TOP m_eval-all.code 10024 4.08pct
PROFILE-TOP m_%new-call-frame.code 7650 3.11pct
PROFILE-TOP m_eval/with-call-frame.code 6889 2.80pct
```
Gate `G-MARU0016-PROFILE` recomputes these from the recorded sample binary.
Observation: GC mark/allocate dominates (77.11%); interpreter core+frames
16.65%; individual string/list primitives <0.25% each. Caveat: one DLM
module-M interpreted workload on Maru v0.0016; no universality claim. This
selects allocation/frame/GC reduction (or AOT removing interpreted call-frame
allocation) as track-2's first lever, ahead of primitive micro-optimization.

## Gates / suite

Added `G-MARU0016-LITERAL-ALIAS`, `G-MARU0016-SELFHOST`,
`G-MARU0016-PROFILE`; all v0602 and earlier gates retained; suite marker
`V0603-AGENT-ALL-PASS` (full `verify_agent.sh` rc=0, 3199 s). Full verify log:
`out/verify_agent_0603.txt`.
