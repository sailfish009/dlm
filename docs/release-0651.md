# dlm v0.0651 — multi-slot Maru code template induction in REPL

Base: `dlm_v0.0650` learned number-word template induction; runtime
`maru_v0.0027`. Prereg: `00-prereg-0651.sh` (`00-prereg-0651.sha256`).
Gate: `G-DLM-MULTISLOT-TEMPLATE`; suite `V0651-AGENT-ALL-PASS`.

## What was built

Extended `dual_repl.l` template induction to ordered multi-slot requests:
- `:dualtemplearn` extracts ordered numeric tokens (digits or learned
  number words), generalizes body literal slots to `__NUM__` / `__NUM2__`,
  request pattern slots `<NUM>` / `<NUM2>`, stores slot count and name
  template (`add__NUM__`, fixed `lin`), and groups rows by pattern.
- `:code` matches only templates whose slot count equals the request's
  numeric-slot count; instantiates all body/name slots; falls back to
  literal request→code axioms otherwise.
- Persistence hooks now save/load name+body templates with slot counts.

Data: existing single-slot templates (9 rows/3 templates) + synthetic
multi-slot `data/maru_code_multislot.tsv` (4 rows, one template:
linear `(+ (* x N) M)`, function `lin`).

## Observed

- Session A fresh REPL:
  - `:dualtemplearn` single → `rows|9|templates|3`;
  - `:dualtemplearn` multislot → `rows|4|templates|4`;
  - generated/worker exact:
    - `add seven to a number` → `add7` `(+ x 7)`, support 2000;
    - `multiply a number by 6 and add 2` → `lin` `(+ (* x 6) 2)`, worker `26,2`, support 3000;
    - `multiply a number by seven and add five` → `lin` `(+ (* x 7) 5)`, worker `33,5`, support 3000;
    - literal `put a value at the front of a list` → `mll-tok-push`, support 4000;
- Session B fresh `:load state` only (no learning commands):
  - `multiply a number by 9 and add 3` → `lin` `(+ (* x 9) 3)`, worker exact;
  - `multiply a number by ten and add four` → `lin` `(+ (* x 10) 4)`, worker exact;
  - `subtract six from a number` → `sub6` `(- x 6)`, worker exact.
- Session C control single-slot templates only:
  - two-slot request `multiply a number by 6 and add 2` → `none|0|`.
- Gate: `G-DLM-MULTISLOT-TEMPLATE PASS`; suite
  `V0651-AGENT-ALL-PASS`.

## Limits

- Multi-slot induction handles ordered numeric literal slots (digits or
  learned number words) up to placeholder 4; repeated equal slot values and
  multi-number function-name patterns remain future work.
- Multi-slot training data is synthetic arithmetic examples; synthetic
  examples are disclosed as template-induction exercises.
