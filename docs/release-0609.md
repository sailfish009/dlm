# dlm v0.0609 — non-circular CEGIS + label/same_block repair + retract path

Base: `dlm_v0.0608`. Prereg: `00-prereg-0609.sh` (`sha256sum -c
00-prereg-0609.sha256`).

## 1. Label collection / same_block repair

- `src/dlm/ir_emitter_model.l`: `em-label-line?` now tests a trailing `:` using
  `uro-label-line`; `em-scan-ll` includes column-0 block labels in function
  bodies. `tools/compare_emitter_graph.py` and `tools/check_emitter_cegis.py`
  mirror the same body collection.
- Measured: `labels_seen 5895`; residual pair distribution
  `pair_same_block 359 pair_cross_block 0 pair_total 359`. All 359 pairs are
  intra-block on the real runtime corpus; the old vacuous check happened to
  match, and is now non-vacuous (labels actually parsed).
- Literal consumer scan covers all lines of the function except the defining
  line (before and after). Observed before-definition uses: 0; invalid
  literal consumers remain PHI 413 / CALL 241 / RET 17 (STORE 303, UNKNOWN
  153). The late-consumer hypothesis is not observed on this corpus.

## 2. Oracle–hypothesis separation

`src/dlm/ir_emitter_cegis.l` no longer computes validity from feature formulas.
`cg-oracle-o1` / `cg-oracle-pair` apply the candidate rewrite to actual runtime
IR fragments (line removal, token substitution, zext line replacement) and a
native verifier checks token residual refs, def-use availability, CFG
dominance (`uro-cfg-doms` / `uro-dmap-ok?`) and type width. Feature predicates
exist only in `*CG-FEATURES*`; selection uses greedy information gain
(maximizing retained valid matches; no answer-first priority and no manual
per-rule seed lists; synthetic valid cross-block SP1/SP2 prevent the
over-constraint `same_block=1`).

Synthesized rules:

| rule | premises | coverage | rev | retract |
|---|---|---:|---:|---:|
| O1_DROP_LITERAL | cons=NONE | 2428 | 1 | 0 |
| O2_PAIR_SUBST | width_ok=1 | 114 | 1 | 0 |
| O3_PAIR_ZEXT | small=1,width_ok=0,dsttype=%word | 245 | 3 | 0 |
| O4_PAIR_DROP | width_ok=1,oop_uses=2 | 96 | 2 | 0 |
| O5_DIRECT_SUBST_NEG | (prod=LE after refine) | 29 | 1 | **1** |

O1–O4 pair union 359/359, unsound 0. O5 is the required negative-control
retraction path: 245 width-mismatched small→%word instances, oracle valid 0,
retracted (`retract=1`, unsound 29 on residual subset).

## 3. External LLVM verification (independent oracle)

`tools/check_emitter_cegis.py` re-derives instances and rewrites the full
`maru-socket.ll` per synthesized premise, then runs `opt -passes=verify`:

```
ORACLE-CEGIS-OPT O1_DROP_LITERAL rc 0 instances 2428
ORACLE-CEGIS-OPT O2_PAIR_SUBST rc 0 instances 114
ORACLE-CEGIS-OPT O3_PAIR_ZEXT rc 0 instances 245
ORACLE-CEGIS-OPT O4_PAIR_DROP rc 0 instances 96
ORACLE-CEGIS-OPT O5_DIRECT_SUBST_NEG rc 1 instances 245
G-EMITTER-CEGIS-ORACLE PASS
```

Refinement traces are checked against actual invalid counterexamples excluded
at each step; synthetic rejection counts and FEATURES/UNIVERSE fields match
native output. Rewritten modules are written to `out/cegis_o1.ll` …
`out/cegis_o5_neg.ll`.

## 4. Gates / notes

`verify_agent.sh` updated: `G-EMITTER-TOKENIZER`, `G-EMITTER-MODEL`,
`G-EMITTER-PROV`, `G-EMITTER-CEGIS` (includes labels/same_block, actual-rewrite
oracle, O5 retract, opt verify records); suite `V0609-AGENT-ALL-PASS`.
Full `verify_agent.sh` (~1h+) not rerun in this session; targeted gates and
independent oracle passed. `maru_v0.0020` (B1: extend `*word-alias*` to
INTTOPTR/NEG/LOGIC-NOT) remains the next separated compiler promotion step.
