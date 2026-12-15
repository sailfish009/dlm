# dlm 0.0460 — acceptance rate as a metric (exploratory)

The HTTPS path now takes a request path, so different documents can be fetched and
their ingestion measured. This is the first measurement of *what the language layer
refuses*, which is the boundary the deductive line depends on.

**These numbers were measured before any pre-registration was written.** They are
exploratory. `00-prereg-0460.sh` records that fact and the gate below asserts only
that the numbers reproduce; it makes no claim of hypothesis support.

## Corpus and counts
Local `openssl s_server -WWW`, TLS 1.2, pinned self-signed certificate, four
documents fetched into one session (so `atoms` accumulates).

    document   lines  ok  other  atoms  delta
    vocab          6   4      2      4     +4   4 in-vocabulary declarative sentences
    prose          5   0      5      4     +0   3 out-of-vocabulary sentences
    html           8   0      8      4     +0   6 markup lines containing the same sentences
    mixed          6   2      4      6     +2   2 in-vocabulary + 2 prose lines

Two lines of every document are HTTP headers; they abstain.

## What the numbers show
Acceptance is decided by sentence form, not by the source. Prose and markup are
refused wholesale (`(abstain none)`), and the mixed document admits exactly its two
in-vocabulary lines. Markup is decisive: the HTML document contains the same
sentences as the vocabulary document, wrapped in tags, and **none** of them are
accepted — the tokenizer sees `<p>alice` as a word.

This is the honest shape of the boundary: the kernel is not wrong about these
sentences, the reader cannot represent them.

## Gates
`verify_tls.sh` block 2 (`V0460-HTTPS`) fetches the sentence file and asserts
`ok >= 3`, `HT-ALICE`, `HT-BUDGET`; block 3 (`V0460-ACCEPT`) refetches the four
documents and asserts the exact four count lines above. Offline suite unchanged:
`V0460-ALL-PASS`, 31 agent gates.

## Confirmation plan (0.0461)
A fresh corpus (six documents never used here) with thresholds fixed before
measurement: in-vocabulary `ok/lines >= 0.6`, prose and markup `<= 0.2`, and mixed
admits exactly the in-vocabulary line count. The 0.0460 numbers are not to be cited
as evidence for that hypothesis.

## Boundaries
- Four documents, one vocabulary of 3 users / 2 acts / 4 resources / 1 state.
- Line counts include HTTP headers, so `ok/lines` is depressed by 2 lines in every
  document; the `delta` column (atoms gained) is the cleaner signal.
- No HTML stripping, no sentence segmentation beyond LF; a document written as one
  long line would be a single (refused) sentence.
