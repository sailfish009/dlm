# dlm 0.0527 — acceptance criterion 2: fetched web text enters the kernel as open-predicate observations

Note: the working copy in `dlm_v0.0526` was edited in place during this work; `dlm_v0.0527` is the
authoritative tree (same code, V0527 labels).

## Changes
- `src/maru/source/c/maru_ta.c`: third trust anchor **ISRG Root X2** (EC, secp384r1) for
  simple.wikipedia.org (Let's Encrypt chain); anchor list: local test root, ISRG X1, ISRG X2.
- `src/maru/source/c/maru_tls.c`: HTTP request now includes `User-Agent: maru-dlm/0.0527`
  (Wikipedia returns 403 without it); response buffer 4096 -> 32768 and early-stop 300 -> 16000.
- `src/dlm/lang/open_sem.l` (new, channel after fgrammar): open-predicate extractor with no domain
  vocabulary. Tokenizer lowercases and strips non-word punctuation; a small function-word/boundary
  list (`the, of, in, called, known, ...`) delimits noun phrases. Templates:
  - copula `<subj> is|are|was|were <np>` -> `(atom <np-head> (<subj>))`
  - possession `<subj> has|have|had <np>` -> `(atom have (<subj> <obj-head>))`
  - modal `<subj> can|could <verb> [<obj>]` -> `(atom can (<subj> <verb> [<obj>]))`
  - three-token SVO `<subj> <verb> <obj>` -> `(atom <verb-stem> (<subj> <obj>))` (trailing `-s` dropped)
  Anything else abstains.
- `src/agent/agent.l`:
  - `json-extract` (naive string search + JSON string unescape) pulls the `extract` field from REST
    API JSON; otherwise the response is HTML-cleaned.
  - `os-ingest-one` / `os-ingest-sents`: accepted observations become kernel facts in `pv-sfacts`
    (ids `o1, o2, ...`), and are recorded in `pv-obs` as `(atom sentence tpl)`.
  - new ops: `(dlm 'https-open host port path)` (DNS + SNI/Host + CA validation + extraction +
    ingestion) and `(dlm 'observations)`; `pv-prov` journal line `open <host> <ip> <path> <port>
    <bytes> <x509> <epoch> <sentences> <ok>`.
  - boundary check for `https-open` in `src/dlm/boundary.l`.
- Evidence: `data/tls/open_sentences.txt`, `src/agent/test_open_host.l`, `src/agent/test_net_open.l`;
  gates `V0527-OPEN` (verify_tls.sh) and `V0527-NET` (verify_net.sh).

## Measured (observed)
- Offline fixture (8 sentences, local DNS + local s_server, x509=32): `ok 5 other 3`, atoms
  `blue(sky)`, `have(birds,wings)`, `can(cats,climb)`, `burn(fire,wood)`, `need(plants,sunlight)`
  — none of these predicate names appear in the closed `deep_sem` vocabulary. Abstained: one copula
  with pronoun subject (`this is a simple ...`), one over-long sentence, one stop-word-only line.
  All five atoms verified via `(dlm 'holds ...)` = true; `(dlm 'observations)` = 5.
- Real fetch `simple.wikipedia.org/api/rest_v1/page/summary/Water` (DNS 1734780640, x509=32 against
  ISRG Root X2, bytes ~4968): `sents 8 ok 2 other 6 atoms 2`:
  `compound(water)` and `have(water,tension)`; `(dlm 'holds "compound" "water")` = true; provenance
  journal `open simple.wikipedia.org <ip> /api/rest_v1/page/summary/Water 443 ... 32 ... 8 2`.
- Suites: `verify_tls.sh` -> `V0527-TLS-ALL-PASS`; `verify_all.sh` -> exit 0,
  `V0527-ALL-SUITES-PASS` (agent 75 gates + offline + TLS + lang + secrets + self-host gen 1);
  `verify_net.sh` -> `V0527-NET PASS` (both 0526 and 0527 blocks).

## Limits
- Extraction is rule-based and blunt: no POS tagger, so noun-phrase heads are chosen by boundary
  words; some observations are wrong (`page have` style errors possible); pronoun subjects (`it`,
  `this`) abstain; coverage on ordinary prose is low (2/8 on the Water summary).
- `have` object head can still be mis-selected when a participle sits before the real noun.
- Only English-ish ASCII words; numbers are kept as tokens; hyphen/apostrophe retained.
- The real-fetch gates need outbound DNS/TCP; offline/synthetic checks are in `verify_tls.sh`.
