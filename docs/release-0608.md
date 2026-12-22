# dlm v0.0608 — Step 2 entry: audit repair + native CEGIS

Base: `dlm_v0.0607`. Prereg: `00-prereg-0608.sh`
(`sha256sum -c 00-prereg-0608.sha256`).

## 1. Independent audit defects fixed

1. **Maru character-literal tokenizer** (`src/dlm/ir_emitter_model.l`):
   `em-tokenize-file` now recognizes `?c`, `?\c`, `?\xNN` tokens. Previously
   `emit-llvm.l:65 (putnext ?\")` opened a fake string that swallowed
   `(define-function word-operand ...)` (1418-byte token). With the fix,
   `word-operand` is in `*EM-FUNC-BODIES*` and `ptrtoint` is restored on all
   20 emitters that call it; plus direct-literal `STORE-I8` gives **21**
   emitters carrying `ptrtoint` (oracle `ORACLE-EMITTERS ... ptrtoint 21
   mismatch 0`). Template extraction now resolves helper refs (`em-ops-of-
   form-deep`) for cmp/arith templates as well.
2. **Direct source oracle** (`tools/compare_emitter_graph.py`): removed
   hardcoded `expected_pairs()` / `exp_summary`; the oracle now re-parses
   `emit-llvm.l` and `maru-socket.ll` and compares every emitter op set,
   summary field, pair map, and multi-use record against native output.
   Legacy Python lowering-graph diff remains documented (`native_only`
   LOAD-CELL/SPONENTRY/STORE-CELL, `graph_only` NE).
3. **Multi-use consumer + whitespace body** (`src/dlm/ir_emitter_model.l`):
   `em-consumer-list` returns every use; 3 `same_i8 LOAD-I8->STORE-I8` pairs
   report 2 uses each (`@@EMITTER-MULTI ... 2`) and `multi_use 3`. Function
   body collection accepts space- or tab-indented lines (no metric change).

Residual counts remain unchanged from v0607: 509 functions, dead_lit 2428,
dead_all 2667, word_const 0, word_reg 111, i1 233, i8 12, same_i8 3,
roundtrip_total 359, bitcast 17, indirect 17, unknown 0.

## 2. Step 2 CEGIS engine (native Maru Lisp)

`src/dlm/ir_emitter_cegis.l` + `src/agent/ir_emitter_cegis_run.l` synthesize
rule premises over feature predicates (width match, small width, dst type,
use count, same block, consumer/producer/kind) with an oracle over the full
runtime corpus plus synthetic adversarial instances. Over-general empty
premises are refined one counterexample at a time:

| rule | synthesized premises | coverage | rev | rejected CEs |
|---|---|---:|---:|---|
| O1_DROP_LITERAL | uses=0 | 2428 | 1 | real invalid 1127 (PHI 413, CALL 241, RET 17); synthetic PHI/CALL/RET |
| O2_PAIR_SUBST | width_ok=1,same_block=1 | 114 | 2 | width mismatch i1, cross-block synth |
| O3_PAIR_ZEXT | width_ok=0,small=1,dsttype=%word,same_block=1 | 245 | 4 | word_reg width1, synth type, cross-block |
| O4_PAIR_DROP | width_ok=1,oop_uses=2,same_block=1 | 96 | 3 | i1 width0, multi-use oop=3, cross-block |

Pair partition union = 359/359 (O3 245 + O4 96 + O2-only multi-use word 18),
`unsound 0`, `retract 0`. Independent oracle:
`tools/check_emitter_cegis.py` => `G-EMITTER-CEGIS-ORACLE PASS`.

## 3. Gates / reproduction

New gate block in `verify_agent.sh`:
- `G-EMITTER-TOKENIZER` — ptrtoint restored on 20 emitters.
- `G-EMITTER-MODEL` — native 42/43 + direct reparse `G-EMITTER-ORACLE PASS`.
- `G-EMITTER-PROV` — summary + 359 pairs + 3 multi-use records.
- `G-EMITTER-CEGIS` — native CEGIS rules + independent oracle PASS.

Targeted reproduction (no full 1h verify_agent rerun in this session; use
`MARU_ROOT=/research/maru_v0.0019` or default runtime):

```bash
cd /research/dlm_v0.0608
export MARU_ROOT=/research/maru_v0.0019; source tools/maru_env.sh
"$MARU" $FILES src/agent/ir_emitter_model_run.l > out/ir_emitter_model_run.txt
python3 tools/compare_emitter_graph.py
"$MARU" $FILES src/agent/ir_emitter_cegis_run.l > out/ir_emitter_cegis_run.txt
python3 tools/check_emitter_cegis.py
```

Observed targeted markers: `G-EMITTER-ORACLE PASS`,
`G-EMITTER-CEGIS-ORACLE PASS`; suite marker `V0608-AGENT-ALL-PASS` in
`verify_agent.sh`.

## 4. Step 3 recommendation (maru_v0.0020 first promotion target)

Choose **target B** (extend `*word-alias*` to INTTOPTR/NEG/LOGIC-NOT and defer
literal `inttoptr`): it directly attacks the largest causal clusters —
O1 dead-literal 2428 and O2/O4 same-width pairs 114 (single-use drop 96 +
multi-use subst 18) — with CEGIS premises as acceptance predicates
(`uses=0`; `width_ok=1`; `oop_uses=2` for pair removal; `same_block=1`).
Target A (`%compile/and-or` direct BRIF) only addresses the 245 small-width
subset (O3) and needs a control-flow proof. Validate the chosen single
variable to `selfhost_fixedpoint.sh` generation 2 before any second rule.
