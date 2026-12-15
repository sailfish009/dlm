# dlm 0.0475 — token cost of generated code, measured

0.0473 rewrote existing files and saved 0.31% — because the hand-written core rarely
uses the new surface. The claim that compactness matters is about **code a model
emits**, so this release measures that instead.

## Corpus
`tools/gen_code_corpus.py` emits 22 pairs of equivalent snippets in two notations:
lambdas, `let`/`with`, DLM rule candidates with `clause`, filters with `[...]`,
`fn`/`def`/`aif`/`awhen`, and nested lambdas.

## Result
    pairs=22   chars  std=976  cmp=629   (-35.6%)
    tokens     std=453  cmp=294   (-35.1%)   ; proxy tokenizer, not BPE
    semantic   equal=22/22  diff=[]

    P1 chars <= -20%      SUPPORTED
    P2 tokens <= -15%     SUPPORTED
    P3 semantic equality  SUPPORTED

Per-pair character deltas show where the gain comes from:

    keep0 -85%   (explicit recursion block -> [> _ 1])
    lam*  -62..-65%
    nest0 -43%   aif0 -38%   def0 -38%
    fn0   -18%   nest1 -10%
    rule*  -4%   (clause vs l-rule: same length nearly)
    let2   +4%   (with vs let: identical)

`[...]` pays off when a lambda appears; `clause` barely wins over `l-rule` because
the arrow surface costs about what the constructor call did. The 35% aggregate is
driven by lambda-heavy code, which is exactly the shape a model produces when it
writes predicates and filters.

## One corpus error, caught by P3
The first run had `(map f xs)` compared against `(arc-mappend f xs)` — different
operations, values `((1 1) (2 2))` vs `(1 1 2 2)`. P3 caught it (21/22) and the pair
was corrected to `map` vs `map (fn ...)`. Equality of meaning is a gate, not an
assumption.

## Gates
`V0475-TOKENS` regenerates the corpus, evaluates both notations in Maru, and asserts
all three verdicts. Full suite: `V0475-ALL-PASS`, `V0475-TLS-ALL-PASS`,
self-host fixed point PASS.

## Boundaries
- The token count is a bracket/symbol proxy, not a real BPE vocabulary; the ratio is
  indicative, not a provider bill.
- 22 hand-written pairs, not a distribution over model outputs.
- No equivalence proof beyond evaluation on fixed inputs; pairs that are functions are
  compared at one argument point.
