# dlm 0.0488 — Arc-length names, and a measurement that refuses to flatter them

0.0486 measured Maru's reserved words at **7.9 characters on average against Arc's 3.8**.
0.0471 had matched Arc only for the lambda surface (`fn`, `def`, `mac`, `with`, `aif`,
`awhen`); the combinators stayed `arc-keep`, `arc-rem`, … — *longer* than Arc's `keep`, `rem`.

## Added (`src/maru/source/arc.l`)
    keep rem some all dedup mappend        ; un-prefixed aliases, arc-* kept

`keep/rem/some/all/dedup/mappend` were verified absent from the entire core and DLM before
the rename (`is`, `for` are already defined in Maru itself, and were left alone).

    AL-ALL6 true        ; all six aliases agree with their arc-* originals

## Measured (12 representative call sites)
    chars   266 -> 218   (-48)     = exactly 4 per call, the length of "arc-"
    tokens  104 -> 104   (+0)
    core arc-* occurrences: 0

Two results worth separating:

**1. The token count does not move.** Under the bracket/symbol proxy used since 0.0475, an
identifier is one token however long it is. Shortening `arc-keep` to `keep` therefore buys
**characters, not tokens**. This qualifies the headline from 0.0475: that −35.6% came from
*deleting* tokens (brackets, lambda parameter lists), not from shortening names.

**2. The in-tree effect is zero by construction.** No core or DLM file calls any `arc-*`
function, so renaming them changes nothing in this tree. The aliases exist for code a model
*writes*, where the density of combinator calls is unknown. Pre-registered as a predicted
negative (P3) rather than discovered afterwards.

## The BPE question is not settled
A real subword tokenizer might split `arc-keep` into two tokens (`arc`, `-`, `keep`) while
`keep` stays one, which would make the rename pay. That is a **hypothesis**: no tokenizer model
is available offline in this environment (`tiktoken` and `transformers` are absent, and the
Hugging Face cache holds no `tokenizer.json`). Recorded as unmeasured rather than assumed.

## Verified
    G-ALIAS PASS (alias equivalence, char delta, token invariance, in-tree count)
    V0488-ALL-PASS (45 agent gates)   V0488-TLS-ALL-PASS
    self-host fixed point             PASS (image1 == image0)

## Boundaries
- The char figure is for 12 hand-written call sites, not a distribution over model output.
- Aliases are thin wrappers; they add one call frame per use, which the timing was not
  measured to detect at this scale.
- The proxy tokenizer is insensitive to identifier length by design, so it cannot rank naming
  choices; only a real BPE vocabulary could.
