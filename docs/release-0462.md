# dlm 0.0462 — recovering the sentences that markup was hiding

0.0461 showed that the same three sentences are refused when wrapped in `<li>` and
accepted when not. This release adds a tag stripper inside Maru and measures
whether the sentences come back unchanged.

## Method
`strip-walk` scans a line and drops everything between `<` and `>`; `<li>carol can
read budget</li>` becomes `carol can read budget`. Nothing else is transformed — no
entity decoding, no whitespace normalisation. The operation is selected per call
(`(dlm 'https-strip ip port path)`), so the stripped and raw paths are always
measured on the same document in the same session.

## Results (pre-registered in `00-prereg-0462.sh`)
    document / mode          lines  ok  other  atoms
    v2_html  raw                 8   0      8      0
    v2_html  stripped            6   3      3      3
    v2_vocab stripped            7   5      2      8

    P1 recovery      ok == 3                                  HOLDS
    P2 identity      carol/bob/alice facts all true            HOLDS
    P3 control       raw ok == 0                               HOLDS
    P4 harmlessness  vocab stripped ok == 5 (unchanged)        HOLDS

Line counts differ between raw and stripped because lines that become empty after
stripping (`<!doctype ...>`, `</body></html>`) are skipped as blank.

## What it shows
Wrapping costs all three sentences; stripping returns exactly three; and the
recovered sentences produce the same facts as when they are ingested without tags
at all. The stripper is not repairing the text — it is removing one syntactic layer
that the tokenizer could not cross.

## A bug worth recording
The first attempt reported `ok 0` for the stripped document: the `strip` argument
had been added to `https-read`'s parameter list but the body still called
`ingest-lines` on the unstripped lines. The gate caught it because the stripped run
was byte-identical to the raw run — a coincidence that a weaker assertion
(`ok >= 0`) would have hidden.

## Gates
`V0462-STRIP` asserts the three count lines and the three facts; the earlier TLS,
HTTPS, acceptance and confirmation blocks are unchanged. Offline: `V0462-ALL-PASS`,
31 agent gates.

## Boundaries
- Stripping is per line and does not handle tags spanning lines, `<script>` bodies
  (their contents would be ingested as text), or entities (`&amp;` stays literal).
- The request path is fixed per call and there is no URL parsing; the corpus is 11
  documents served locally.
- No intra-line sentence segmentation: a paragraph on one line stays one sentence.
