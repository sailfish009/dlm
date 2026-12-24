# dlm v0.0626 — diagnostic abstain on unknown heads/leaves

Base: `dlm_v0.0625` (runtime `maru_v0.0027`). Prereg:
`00-prereg-0626.sh` (`00-prereg-0626.sha256`). Gate:
`G-DLM-DIAG-ABSTAIN`; suite `V0626-AGENT-ALL-PASS`.

## Change

`src/dlm/maru_eval_learn.l` prediction now returns `abstain` instead of a
confident fallback class when a form has an unseen list head, non-string head,
unseen symbol leaf, or any child predicted `abstain`. Saved v0.0624/0625 model
state loads unchanged without retraining.

## Observed

- Known core forms preserve classes: `(+ 1 2)`→num, `(equal 1 2)`→nil,
  `(list 1 2)`→list, `(car 5)`→err-segv, `0`→num-zero, `true`→bool.
- Unknown head `(foo 1 2)`, unknown symbol leaf `foo`, and nested
  `(if true (foo 1) 2)` all predict `abstain`.
- Loaded state observed count > 0; no `:mseingest`/`:mslingest` retraining.
- Gate `G-DLM-DIAG-ABSTAIN PASS`; suite `V0626-AGENT-ALL-PASS`.
