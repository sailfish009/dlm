# dlm v0.0644 — MeowLLM checkpoint head-to-head audit

Base: `dlm_v0.0643` REPL-native MeowLLM learner + downloaded
`/research/MeowLLM/checkpoints/best.pt`; runtime `maru_v0.0027`.
Prereg: `00-prereg-0644.sh` (`00-prereg-0644.sha256`). Gate:
`G-DLM-MEOW-HEADTOHEAD`; suite `V0644-AGENT-ALL-PASS`.

## What was measured

Evaluated the actual MeowLLM `best.pt` checkpoint (3,447,552 params) on
the same 38 `EVAL_PROMPTS` with the same weak/strict gates:
- 10 deterministic sampling seeds (`torch.manual_seed(0..9)`,
  temperature 0.8, top_k 40, max_new_tokens 60);
- greedy decoding (`top_k=1`, temperature 1.0);
- compared against the saved DLM v0.0643 audit results.

## Observed

| model | weak gate | strict gate |
|---|---:|---:|
| MeowLLM `best.pt`, sampling mean over 10 seeds | **32.1/38 = 84.5%** | **28.4/38 = 74.7%** |
| MeowLLM `best.pt`, sampling max over 10 seeds | 34/38 = 89.5% | 31/38 = 81.6% |
| MeowLLM `best.pt`, greedy | 28/38 = 73.7% | 23/38 = 60.5% |
| **DLM v0.0643 REPL deductive learner** | **36/38 = 94.7%** | **36/38 = 94.7%** |

- MeowLLM sampling mean weak **84.5%** reproduces the published **84.2%**
  closely; its strict mean is **74.7%**, max **81.6%**.
- DLM v0.0643 weak **94.7%** and strict **94.7%** exceed MeowLLM
  mean, max, and greedy on both gates; DLM in-domain category judgement
  remains **28/30 = 93.3%**.
- Gate: `G-DLM-MEOW-HEADTOHEAD PASS`; suite `V0644-AGENT-ALL-PASS`.

## Interpretation / limits

- This fills the earlier caveat: MeowLLM strict gate is now directly
  measured with the downloaded checkpoint and is lower than DLM's strict
  result. DLM still uses 3000-row balanced training data and symbolic
  sentence-axiom composition; MeowLLM uses 19k rows and a 3.45M transformer.
- MeowLLM weak mean matching its published 84.2% validates the evaluation
  setup and checkpoint.
- Weak gate remains vacuous for constant short replies (documented in
  v0.0643); strict gate is the primary non-vacuous comparison.
