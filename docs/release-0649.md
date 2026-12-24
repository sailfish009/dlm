# dlm v0.0649 — parameterized Maru code template induction in REPL

Base: `dlm_v0.0648` dual NL/Maru REPL bridge with web-grounded talk;
runtime `maru_v0.0027`. Prereg: `00-prereg-0649.sh`
(`00-prereg-0649.sha256`). Gate: `G-DLM-TEMPLATE-SYNTH`; suite
`V0649-AGENT-ALL-PASS`.

## What was built

Extended `dual_repl.l` with REPL-native parameterized code-template
learning:
- `:dualtemplearn PATH` reads request/code TSV examples, extracts the
  numeric token from the request and matching numeric literal in code
  body/function-name suffix, generalizes `(pattern, prefix, params,
  __NUM__ body, cue stems, support)`, groups examples by request pattern,
  and builds template cue idf table.
- `:code REQUEST OUTFILE` first instantiates a matching parameterized
  template when the request has a numeric slot; otherwise falls back to
  the literal request→code axiom matcher.
- Templates are saved/loaded with the dual session persistence hooks.

Data: `data/maru_code_templates.tsv` contains 9 synthetic arithmetic
examples forming 3 templates (add/sub/mul); existing 3 real literal code
axioms remain in `data/maru_code_axioms.tsv`.

## Observed

- Session A:
  - `:dualcodelearn` → rows|3|3;
  - `:dualtemplearn` → rows|9|templates|3;
  - held-out requests generated exact Maru functions and passed isolated
    worker tests:
    - `add 7 to a number` → `(define-function add7 (x) (+ x 7))`,
      `(add7 5)=12`, `(add7 10)=17`, support 2666;
    - `subtract 4 from a number` → `(define-function sub4 (x) (- x 4))`,
      `(sub4 10)=6`, `(sub4 8)=4`, support 2666;
    - `multiply a number by 5` → `(define-function mul5 (x) (* x 5))`,
      `(mul5 6)=30`, `(mul5 2)=10`, support 2666;
    - literal `put a value at the front of a list` → `mll-tok-push`,
      support 4000, worker tests exact;
  - saved state contains `pv-dual-saved-templates`.
- Session B fresh `:load state` only (no learning commands):
  - generated `add8` `(+ x 8)`, `sub6` `(- x 6)`, `mul9` `(* x 9)` with
    support 2666 and worker tests exact; literal `mll-tok-push` retained;
  - template persistence verified.
- Session C no-template control: `:code add 7 to a number` → `none|0|`.
- Gate: `G-DLM-TEMPLATE-SYNTH PASS`; suite `V0649-AGENT-ALL-PASS`.

## Limits

- Template induction currently handles one numeric slot with digit requests
  and simple function-name suffix/body-literal substitution; synthetic
  arithmetic examples are used to exercise generalization.
- Broader multi-slot/operator/string templates and natural-language number
  words remain future work.
