# dlm 0.0468 — [C] can surface features predict what the kernel accepts?

The acceptance boundary measured in 0.0460–0.0461 is sharp: in-vocabulary lines are
accepted, prose and markup are refused. This release asks whether that boundary is
*predictable from cheap surface features*, using the kernel itself as the labeller.

## Setup
- Corpus: 12 synthetic documents × 10 lines, generated deterministically
  (`tools/make_corpus.py`): vocabulary, prose, `<li>`-wrapped, semicolon-joined,
  mixed, capitalised, trailing-comma, rule, negation, guard, state.
- Labels: 120/120 obtained from `(dlm 'read ...)` — 65 ingested, 55 abstain. No human
  labelling.
- Features (8): token count, lexicon-coverage fraction, capitalised first token,
  period, comma, semicolon, `<`, `>`.
- Model: logistic regression (numpy, deterministic). Split by **document**, not by line.

## Pre-registered result
    holdout acc = 0.667     majority baseline = 0.500
    P1 acc >= 0.85            REJECTED
    P2 acc >= baseline + 0.15 SUPPORTED (0.667 >= 0.650)
    P3 tag-feature ablation drops >= 0.10  REJECTED (it rose to 1.000)

## The design flaw that produced P3, and what it exposed
The alternating document split put the only markup document in the training half, so
the test half contains no line with `<` or `>`. The tag features are therefore
constant on the test set: their learned weight becomes a pure bias error, and removing
them *improves* accuracy to 1.000. That is an artefact of the split, not evidence about
markup.

Re-running with a type-stratified split (post-hoc, exploratory, labelled as such):

    stratified acc = 0.500   baseline = 0.667

i.e. worse than always predicting the majority class. The reason is visible in the
features: capitalised (`Alice`) and comma-suffixed (`report,`) lines look acceptable to
"lexicon coverage 1.0" because the feature normalises case and strips punctuation,
while the tokenizer does neither and refuses them. A coarse coverage fraction cannot
express "every token must be an exact lexicon entry".

## What this means for the [C] axis
Simple surface features plus a linear model do **not** reproduce the kernel boundary;
they are below the majority baseline on a fair split. The boundary is decided by exact
token identity and pattern shape, which is what the existing parser encodes directly.
A learned model would need token-level features (per-token lexicon membership,
positional pattern), which is a different and larger experiment.

So this [C] probe does not show that a network would help — it shows that this cheap
family is inadequate, and it identifies the minimum representation (token-level) that
any future [C] attempt must use to beat a rule-based parser.

## Gates
`V0468-MODEL` re-runs corpus generation, kernel labelling, training and asserts the
reproduced numbers and verdicts, including the rejected ones. `V0468-ALL-PASS`
(offline), `V0468-TLS-ALL-PASS` (network).

## Boundaries
- 120 lines, 12 synthetic documents, one small vocabulary; results are about this
  corpus shape.
- The exploratory stratified split was chosen after seeing the first result and is
  reported as exploratory, not as a confirmation.
- The model is trained on kernel labels only, so it measures predictability of the
  kernel's decision, not of any external notion of correctness.
