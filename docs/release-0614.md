# dlm v0.0614 — residual IR class audit outside the old 359-pair schema

Base: `dlm_v0.0613`. Prereg: `00-prereg-0614.sh` (`00-prereg-0614.sha256`).

## Change

`tools/check_emitter_newresid.py` extends the frozen emitter audit to residual
patterns outside the v0019 359-pair/dead-literal schema:

- re-extracts the emitter graph from `emit-llvm.l` (43 forms);
- re-scans old O1-O4 rule matches: v0019 has 2883 rule matches (union 359
  pairs), v0024-v0027 have 0 and residual pair/dead_lit/dead_all/unknown = 0;
- parses the new residual class `(icmp eq %oop null + zext + inttoptr)` and
  related bool/BRIF metrics directly from IR for v0024-v0027.

## Observed

| version | lines | ptrtoint | eq0 | icmp_ne | int_i1 | logicnot |
|---|---:|---:|---:|---:|---:|---:|
| v0.0024 | 51490 | 2172 | 757 | 2056 | 1288 | 57 |
| v0.0025 | 49574 | 2172 | 757 | 1096 | 332 | 57 |
| v0.0026 | 48640 | 1704 | 34 | 1586 | 332 | 57 |
| v0.0027 | 48537 | 1704 | 34 | 1570 | 323 | 32 |

`maru_v0.0027` B8 ((not X) if/while condition direct branch) reduces
logicnot chains 57 -> 32, lines 48640 -> 48537, `inttoptr i1` 332 -> 323,
`icmp ne %oop` 1586 -> 1570 with ptrtoint/eq0 unchanged and residual invariants
zero. Gate `G-EMITTER-NEWRESID-B8 PASS`, suite `V0614-AGENT-ALL-PASS`.

## Files

- `tools/check_emitter_newresid.py`
- `out/emitter_newresid_audit.json`, `out/emitter_newresid_0614.txt`

## Note

Only targeted gate `G-EMITTER-NEWRESID-B8` was rerun; full `verify_agent.sh`
(~1 h+) was not rerun, per standing practice.
