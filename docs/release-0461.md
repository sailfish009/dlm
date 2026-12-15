# dlm 0.0461 — acceptance boundary confirmed on a fresh corpus

0.0460 measured acceptance without pre-registration. This release repeats the
measurement on six documents that had never been used, with thresholds fixed
beforehand in `00-prereg-0461.sh`, and reports each prediction as it came out.

## Results (seeds of the corpus are new; server and certificate identical)

    document    bytes  lines  ok  other  atoms  prediction           verdict
    v2_vocab      183      7   5      2      5  ok>=5 and ok/lines>=0.6   HOLDS (0.71)
    v2_prose      277      5   0      5      5  ok==0                     HOLDS
    v2_html       196      8   0      8      5  ok==0                     HOLDS
    v2_mixed      312      8   3      5      8  ok==3 exactly             HOLDS
    v2_oneline    129      3   0      3      8  ok==0                     HOLDS
    v2_neg        164      6   4      2     10  negs==3 and guards==1     HOLDS

Two header lines belong to every document and always abstain, which is why
`ok/lines` never reaches 1.

## What the confirmations mean
- In-vocabulary declarative sentences are accepted whatever the source
  (0.0460 and 0.0461 corpora differ in every sentence).
- Prose is refused wholesale — six independent sentences across two corpora, none
  accepted, and never a partial acceptance that would suggest lucky tokenisation.
- Markup is refused wholesale **even when it wraps sentences the reader accepts
  verbatim**: `v2_html` contains three sentences that `v2_vocab` had just accepted,
  and wrapping them in `<li>` drops acceptance to zero.
- The mixed document admits exactly its three in-vocabulary lines, not more.
- A line containing four sentences separated by `;` is one line and is refused as
  a whole: there is no sentence segmentation inside a line.
- Prohibitions and guards survive the network path: `negs 3`, `guards 1`.

## What this establishes
The reader's boundary is a property of the text's *form*, and it is stable across
corpora. Any claim that DLM "reads documents" from the web must state which of
these six shapes the document has. Markup is the largest recoverable loss, since
the sentences inside it are already within the vocabulary.

## Gates
`V0461-CONFIRM` asserts the six exact count lines; `V0461-ACCEPT` keeps the 0.0460
numbers reproducing; the three TLS arms are unchanged. Offline: `V0461-ALL-PASS`,
31 agent gates.

## Boundaries
- Six documents, one small vocabulary (3 users, 2 acts, 4 resources, 1 state).
- `other` counts headers, so the ratio is depressed by 2 for every document; the
  `atoms` column is the cleaner signal of what was learned.
- No HTML stripping, no intra-line segmentation, no Unicode beyond ASCII.
