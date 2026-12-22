# dlm v0.0607 — native emitter-IR causal model (Step 1)

Base: `dlm_v0.0606`. Prereg: `00-prereg-0607.sh`
(sha256 `d65a9fdf6282d4c519236fbb79c3d3b00eb92861191b81faef34146fef9b35a2`).

## What was added (native Maru Lisp)

- `src/dlm/ir_emitter_model.l`: native S-expression tokenizer/parser over
  `maru_v0.0019/src/maru/source/compiler/emit-llvm.l`:
  - comment/string aware tokenizer, nested form parser;
  - extracts `define-instruction` forms including nested memory-block and
    conditional emitters, skips quoted template placeholders (`,instr-name`);
  - resolves `define-function` helper templates called by emitters
    (`emit/*-local`, `emit-llvm-call`, etc.) to emitted LLVM opcodes;
  - extracts `define-cmp-instruction` / `define-arithmetic-instruction`
    macro invocations and comparator/op maps;
  - scans `maru_v0.0019/runtime/maru-socket.ll` 509 functions, token-counts
    each function for dead inttoptr, builds producer/consumer def-use maps,
    and attributes residual pairs to emitter names.
- `src/agent/ir_emitter_model_run.l`: emits `@@EMITTER ...@@`,
  `@@EMITTER-PROV ...@@` and summary lines; native execution only Maru Lisp
  (286 s under the DLM default Maru runtime).
- `tools/compare_emitter_graph.py`: independent oracle comparing native
  output to `maru_v0.0019/out/compiler_lowering_graph.json` and expected
  attribution counts; writes `out/emitter_model_audit.json`.

## Observed results

Native extraction:
```
@@EMITTER-GRAPH (emittergraph unique 42 forms 43 dups 1 nodes 42)@@
```
42 unique emitters from 43 concrete define-instruction forms (SPONENTRY
appears twice in if/else) + 5 cmp macros + 9 arithmetic macros, and 0
commented NE. Independent graph diff:
```
native=42 graph=40 common=39
native_only=['LOAD-CELL','SPONENTRY','STORE-CELL']
graph_only=['NE']
```
This exposes two defects in the old Python graph oracle: it skips nested
`when-at-expand`/conditional `define-instruction` definitions and counts the
commented `;; (define-cmp-instruction NE "ne")` line via regex. Native
extraction resolves helper function templates (e.g., STORE-OOP via
`emit/store-oop-local` yields `store,getelementptr`) rather than raw body
token noise (`define` in every emitter).

Residual attribution (`maru_v0.0019` runtime `.ll`, sha `938120e6…`):
```
@@EMITTER-PROVSUM (emprovsum functions 509 dead_lit 2428 dead_all 2667 word_const 0 word_reg 111 i1 233 i8 12 same_i8 3 roundtrip_total 359 bitcast 17 indirect 17 unknown 0)@@
```
All 359 residual roundtrip pairs attributed to emitter pairs (0 UNKNOWN):
- i1: EQ->EQ 193, LE->EQ 29, LT->EQ 11
- i8: LOAD-I8->EQ 8, LOAD-I8->SUB 4; same_i8 LOAD-I8->STORE-I8 3
- word_reg: INTTOPTR->ASL 83, LOGIC-NOT->EQ 18, NEG->AND 2, NEG->ASR 1,
  NEG->EQ 6, NEG->LE 1
- dead literal inttoptr 2428 attributed to `LOAD/LITERAL-long` template
  (dead_all 2667 includes 239 non-constant dead inttoptr)
- residual target bitcasts 17 attributed to `BITCAST` (via
  `compile-call-to-<target-function>`), opaque indirect calls 17.

## Gates / suite

`G-EMITTER-MODEL` (native unique 42, graph diff documented, pair+summary
match), `G-EMITTER-PROV` (provenance sum and all pairs attributed 0 unknown).
All v0606 gates retained; full `verify_agent.sh` rc=0, **3576 s**,
`V0607-AGENT-ALL-PASS` (`out/verify_agent_0607.txt`).

Caveats: graph comparison intentionally reports the Python oracle defect
rather than forcing equality; opcode extraction differs from the old graph by
design (helper resolution, no raw-body `define` noise). Attribution covers
the residual classes listed in prereg; other compiler residuals (e.g.,
has-stack-addr tailcall bailout) remain future Step 2 targets.
