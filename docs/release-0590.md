# DLM v0.0590 — type/alias-aware undef pointer repair

Base: `dlm_v0.0589`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Repair change
`repair_undef_body` (Python reference) and native `irn-nearest-ptr`
(`src/dlm/ir_native.l`) now prefer non-`inttoptr` address-like pointer defs
(`alloca`/`gep`/`phi`/`param`) over `inttoptr` boxed pointer values when
repairing an undefined pointer operand; fallback remains any pointer-ish
definition. Def entries now record operator kind so native side can filter
`inttoptr`.

This fixes the v0589 semantic failure: `m_C-string-length.code undef` now
selects the alloca slot `%t0` instead of the preceding `%r2` inttoptr value.

## Results
- Full 509 per-function benchmark:
  - undef compiler accept: **414 / 414** (unchanged)
  - undef purity: **414 / 414**
  - undef exact restoration: **72 -> 264 / 414** (`0.1739 -> 0.6377`)
  - full gate PASS; controls/learned mapping unchanged.
- Native repair equivalence: **54 / 54** mismatch 0.
- Native render/compiler gate: **54 / 54** token-match, opt 54/54, clang 54/54.
- Semantic differential suite (7 self-contained functions, 21 cases):
  - compile ok **21/21**
  - semantic match original **21/21** (previously 20/21 with the `m_C-string-length.code undef` finding)
  - negative control (`memset` wrong ret pointer) still detected.
  - gates `G-NATIVE-SEMANTIC-DIFF`, `G-FULL-IR-PER-FUNCTION-REPAIR`,
    `G-NATIVE-RENDER-REPAIRED`, `G-NATIVE-IR-REPAIR-EQUIV` PASS.

## Gates
- suite marker `V0590-AGENT-ALL-PASS`
- prereg: `00-prereg-0590.sh`, `00-prereg-0590.sha256`.

## Honest limits
- Heuristic still type/operator-kind based, not a full alias/points-to or type
  solver; 150/414 undef cases remain non-exact restorations and could carry
  semantic risk.
- Semantic differential coverage remains 7 self-contained functions / 21 cases.
- Lexer/tokenizer/dependency-prefix selection remain Python; native Lisp owns
  repair/render/splice/write.
- `:irfullbench` still invokes Python scale harness via REPL.
