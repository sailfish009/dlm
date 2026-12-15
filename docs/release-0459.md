# dlm 0.0459 — from an HTTPS response to kernel-admitted facts

0.0458 showed Maru can complete a TLS 1.2 handshake and decrypt a response. This
release closes the loop: the response bytes become Maru text, the text is split
into lines, and each line goes through the same dialogue path as typed English.

## Path
    mb-tls-fetch (decrypted bytes)
      -> tls-resp-string   : one byte at a time via (mb-tls-byte i 0)
      -> str-lines         : split on LF
      -> ingest-lines      : ds-tokens -> parse -> kernel
      -> pv-sfacts / pv-srules / pv-negs / pv-sguards

The byte-at-a-time copy is not a stylistic choice: 0.0455 established that
`<data>` arguments are copied into vm-functions, so C cannot write into a Maru
buffer. Values cross the boundary one way only.

## Measured (local `openssl s_server -WWW`, TLS 1.2, pinned self-signed cert)
    @@HT-FETCH (https bytes 169 lines 6 ok 4 other 2 atoms 3)@@
    @@HT-ALICE true@@      ; "alice can read report"  -> fact
    @@HT-BUDGET true@@     ; rule "if ... summary then ... budget" -> derived
    @@HT-NEGS 3@@          ; "no one can write report" -> 3 prohibitions

Six lines arrive (two HTTP headers, four sentences). The headers are refused with
`(abstain none)` rather than absorbed, and the four content lines land as one fact,
one fact, one rule and one prohibition. The rule then derives a fact the source
never stated, and the query answers `true` because the kernel proved it.

## What this means
A document fetched over TLS now enters the same basis as a sentence typed into the
REPL. Nothing in the ingestion path knows the text came from the network; the
parser and the kernel are the only judges, and unparsable lines are refused.

## Gates
`verify_tls.sh` (needs a local server) runs three blocks:
1. handshake with a pinned anchor -> HTTP response, prefix `HTTP/`
2. `-WWW` served sentences -> `ok >= 3`, `HT-ALICE` and `HT-BUDGET` true
3. same server, no anchor -> `BR_ERR_X509_NOT_TRUSTED (62)`

`V0459-TLS-ALL-PASS`. Offline suite unchanged: `V0459-ALL-PASS`, 31 agent gates.

## Boundaries
- The request line is fixed at `GET /data/tls/sentences.txt HTTP/1.0`; there is no
  URL parsing and no redirect handling.
- The response buffer is 4096 bytes, so a large document is truncated mid-line and
  the tail line is refused.
- MIME decoding, chunked transfer and compression are absent; a chunked response
  would ingest chunk-size lines as noise (they abstain, but they are counted).
- One pinned certificate, TLS 1.2 only.
