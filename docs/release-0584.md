# DLM v0.0584 — staged native Maru Lisp repair operators (br/undef/ret)

Base: `dlm_v0.0583`. First native Maru Lisp port step for repair operators on
real Maru runtime functions. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Native module
`src/dlm/ir_native.l` implements token-level native Maru Lisp repair functions:
- `irn-br-repair`: scans all `br i1` instructions, checks condition type
  against defined SSA types, replaces non-i1 condition with nearest prior i1
  definition (position independent).
- `irn-undef-repair`: maintains parameter/previous-def set; finds an undefined
  SSA operand (excluding type tokens, labels, LHS), replaces with nearest
  pointer-ish definition.
- `irn-ret-repair`: parses blocks/labels, finds block missing terminator,
  selects return value from current block or entry/param defs (matching Python
  dominance-scoped reference), inserts `ret`.
- Python reference `repair_ret_body` tail-call result type parsing was fixed
  (`tail call`/`musttail call` result type now read from token 2) to align with
  native semantics; full per-function metrics unchanged (ret 509/509 accept).

## Equivalence gate
`tools/run_native_ir_repair_bench.py` selects 34 safe real functions (no quoted
strings/array types/comments) and emits `out/native_repair_cases.l` containing
tokenized broken lines + Python-repaired expected lines. `src/agent/ir_native_repair_run.l`
loads the fixture and runs native operators:
- br: **7 / 7** exact token equality
- undef: **7 / 7** exact token equality
- ret: **20 / 20** exact token equality
- mismatch: **0**
- gate: `G-NATIVE-IR-REPAIR-EQUIV PASS`

## Gates
- new `G-NATIVE-IR-REPAIR-EQUIV PASS`
- maintained all v0583 gates including full 509 proof light mode,
  267-subset full graph hash, 100% opcode gap, per-function repair/controls
- suite marker `V0584-AGENT-ALL-PASS`
- prereg: `00-prereg-0584.sh`, `00-prereg-0584.sha256`.

## Honest limits
- Lexing/tokenization and fixture preparation remain Python; native Maru Lisp
  currently implements br/undef/ret operators, not the lexer or compiler call.
- `phi` repair and function isolation splicer are not yet native; next step.
- Sample is safe-filtered 34 functions (7 br / 7 undef / 20 ret), not all 509.
- Native output verified by token equality with Python reference; direct
  native-rendered .ll compiler acceptance/semantic differential test is next.
- `:irfullbench` still runs Python scale harness; native port is incremental.
