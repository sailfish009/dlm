# dlm v0.0620 — Maru language self-learning in the DLM REPL

Base: `dlm_v0.0619`. Prereg: `00-prereg-0620.sh`
(`00-prereg-0620.sha256`).

## Focus

Learn Maru language understanding/generation capability inside DLM REPL from
a generic Maru token stream. Learned state is a persistent symbolic model:
token unigram/bigram/trigram counts and learned top-level start-token
distribution. No task-specific Python translator, rule table, or answer
template is used.

## Implementation

- `src/dlm/maru_lang_learn.l` (loaded via `channel.lst`):
  - generic Maru tokenizer (skips `;` comments, normalizes string literals to
    `"<str>"`, handles char literals/quote/delimiters/atoms);
  - persistent count tables in DLM Lisp hash buckets:
    unigram, bigram `prev -> next`, trigram `prev2/prev1 -> next`, start-token
    counts; vocabulary/hash vocabulary table; top-24 unigram list;
  - `:mllingest MANIFEST [REVERSE]` reads files/manifest in DLM REPL and
    updates the tables; `REVERSE=1` trains on reversed token streams as a
    shuffled-order control;
  - `:mlleval MANIFEST` predicts held-out next tokens with
    trigram→bigram→unigram backoff and reports learned vs unigram top1/top5;
  - `:mllgen N PATH` samples balanced Maru forms from the learned model using
    model-ranked candidates + deterministic LCG + bracket-balance constraint,
    and writes them as quoted forms for fresh-Maru parsing;
  - `:mllingesturl HOST PATH` fetches raw web text via DLM TLS raw fetch and
    adds its tokens to the same learned model;
  - `:mllstatus`, `:mllreset`; `:save`/`:load` hooks serialize/import model
    tables and restore exact evaluation state.
- Corpus snapshot: `data/maru_corpus/train/*.l` (14 real Maru source/test
  files) and `heldout/*.l` (4 real Maru test files), with train/round/heldout
  manifests.
- `src/agent/maru_lang_learn_run.l` and `src/agent/mll_generated_oracle_run.l`
  are the actual REPL driver and fresh-Maru parse oracle.
- `tools/run_maru_lang_learn_bench.py` drives stdin, runs fresh Maru parse,
  computes independent Python expected checks and corpus novelty.

## Observed

- Ingest train corpus: `files 14 tokens 2875 vocab 217 total 2875`.
- Held-out understanding (321 tokens, 4 files):
  - learned: `top1 145/321 (45.2%)`, `top5 211/321 (65.7%)`
  - unigram baseline: `top1 77 (24.0%)`, `top5 180 (56.1%)`
  - reversed-corpus control: `top1 53 (16.5%)`, `top5 118 (36.8%)`
- Accumulation in one REPL:
  - round1: `total 1089, top1 83, top5 170`
  - round2: `total 2001, top1 128, top5 200`
  - round3: `total 2875, top1 145, top5 211`
- Persistence: fresh `:load out/mll_model_state.l` reproduces
  `top1 145, top5 211, uni_top1 77, uni_top5 180, vocab 217, total 2875`.
- Generation: `:mllgen 5 out/mll_generated.l` produced 5 forms:
  - `(f x 5 6)`
  - `(define-function same-binds? f x x 3 2 3)`
  - `(f x x x acc)`
  - `(list index f x)`
  - `(emit f 3)`
  - all 5 balanced, novel token sequences vs training corpus; fresh Maru parsed
    all quoted forms rc0 (`@@MLL-ORACLE-DONE true@@`).
  - before training: `:mllgen` abstains `no-model`.
- Web ingestion: `:mllingesturl raw.githubusercontent.com
  /acmeism/RosettaCodeData/main/Task/FizzBuzz/Common-Lisp/fizzbuzz-1.lisp`
  → `status ok tok=62 total=62 web=1`.
- Gate `G-MARU-LANG-LEARN PASS`, suite `V0620-AGENT-ALL-PASS`.

## Targeted regressions (PASS)

- `G-SELFCODED-MARU-GATE` (`dlm_v0.0618`)
- `G-DED-LANG-BRIDGE`
- `G-WEB-PY2MARU` (`dlm_v0.0619`)

## Honest limits

- The model is symbolic frequency/transition memory (unigram/bigram/trigram +
  start distribution), a first analogue of "weights"; it is not a dense neural
  parameter model.
- Generation is a learned-token constrained balanced walk; fresh Maru checks
  **syntax parse** of quoted forms, not semantic/type/execution validity.
  Generated forms are syntactically parseable and novel, not guaranteed to be
  evaluable programs (e.g. `(define-function same-binds? f x x 3 2 3)`).
- Hand-written bootstrapping parts: generic tokenizer, generic hash-count
  update/lookup/backoff predictor, generic sampling/bracket filter, save/load
  plumbing, REPL driver and fresh-Maru/Python oracle. The learned artifacts are
  token/ngram/start counts and generated forms; no per-task rules are embedded.
- Corpus is small (14 train/4 held-out real Maru files); results are a
  feasibility signal, not a statistical generalization claim.
- Web ingestion currently covers raw HTTPS text from a chosen URL; unrestricted
  autonomous web frontier/search selection is the next integration step.
- Full `verify_agent.sh` (~1 h+) was not rerun; new gate and targeted
  regressions above were run.
