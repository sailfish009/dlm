# dlm v0.0610 — frozen emitter-model / CEGIS rule held-out transfer

Base: `dlm_v0.0609`. Prereg: `00-prereg-0610.sh`
(`00-prereg-0610.sha256`).

## Experiment

No re-learning. The four 0609 synthesized premises were frozen:

- O1_DROP_LITERAL: `cons=NONE`
- O2_PAIR_SUBST: `width_ok=1`
- O3_PAIR_ZEXT: `small=1,width_ok=0,dsttype=%word`
- O4_PAIR_DROP: `width_ok=1,oop_uses=2`

and applied by native Maru Lisp (`src/dlm/ir_emitter_transfer.l`,
`src/agent/ir_emitter_transfer_run.l`) to held-out and counterfactual runtime
`.ll`; every rule match is validated by the actual rewrite oracle.

## Results (native + independent Python oracle)

| version | roundtrip | dead_lit | dead_all | unknown | O1 | O2 | O3 | O4 | union | bad |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| v0015 (held-out) | 3980 | 66 | 299 | 3621 | 66 | 3735 | 245 | 1434 | 3980 | 0 |
| v0016 (held-out) | 359 | 2426 | 2665 | 0 | 2426 | 114 | 245 | 96 | 359 | 0 |
| v0019 (training baseline) | 359 | 2428 | 2667 | 0 | 2428 | 114 | 245 | 96 | 359 | 0 |
| v0020 counterfactual | 248 | 2428 | 2760 | 0 | 2428 | 3 | 245 | 3 | 248 | 0 |
| v0021 | 248 | 0 | 332 | 0 | 0 | 3 | 245 | 3 | 248 | 0 |
| v0022 | 3 | 0 | 342 | 0 | 0 | 3 | 0 | 3 | 3 | 0 |
| v0023 | 0 | 0 | 345 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| v0024 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

- All versions: frozen rules have `bad=0` on every matched instance, and
  missed=0 (union covers all residual pair opportunities).
- v0016 held-out transfer is clean: `unknown=0`, same rule partition with
  held-out counts (dead_lit 2426 instead of 2428, lit_total 3552).
- v0015 held-out exposes an attribution limit: rules transfer soundly
  (`bad=0`, union 3980) while frozen producer/consumer attribution is
  `unknown=3621/3980` because the older runtime IR uses emitter patterns
  outside the 0609 emitter map. Rule premises transfer; causal attribution
  requires per-version emitter extraction.
- v0024 counterfactual: all residual classes and frozen matches are zero.
- Independent oracle (`tools/check_emitter_transfer.py`) matches every field
  and verifies frozen-rule rewrites of held-out v0015/v0016/v0019 modules with
  `opt -passes=verify` rc0 (`G-TRANSFER-HELDOUT PASS`).

## Gates

`verify_agent.sh`: `G-TRANSFER-HELDOUT`, suite `V0610-AGENT-ALL-PASS`.
Native transfer outputs: `out/transfer_v*.txt`; oracle:
`out/emitter_transfer_compare.txt`, audit JSON `out/emitter_transfer_audit.json`.
Full `verify_agent.sh` not rerun; targeted held-out gates passed.
