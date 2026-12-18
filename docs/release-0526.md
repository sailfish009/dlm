# dlm 0.0526 — acceptance criterion 1: hostname + CA-validated HTTPS from Maru, with provenance

## Changes
- `src/maru/source/c/maru_dns.c` (new): syscall-only DNS A-record resolver. Reads the first
  `nameserver` line from `/etc/resolv.conf` (`openat`+`read`), sends a UDP A query, parses the answer
  (compression pointers, CNAME chains skipping non-A records). Returns IPv4 as a long (first octet in
  the high byte), negative error codes otherwise (-1 resolv.conf, -2 socket, -3 send, -4 timeout,
  -5 parse/no A, -6 host length, -7 label, -9 NXDOMAIN). `maru_dns_server(ip, port)` overrides the
  resolver for local tests.
  - Note: the pre-existing `sy5`/`sy6` inline-asm helpers in `maru_tls.c` put arg3 in `r10` and skipped
    `rdx`; both files now use the correct ABI (`rdi,rsi,rdx,r10,r8,r9`). Before the fix a
    `setsockopt(SO_RCVTIMEO)` call was silently failing and `openat` returned ENOTDIR.
- `src/maru/source/c/maru_tls.c`: `maru_tls_host(ptr,len)` sets the server name used for SNI
  (`br_ssl_client_reset`) and the HTTP `Host:` header (default stays `maru-test` so existing local
  tests are unchanged); `maru_tls_x509()` exposes `txc.err` (32 = `BR_ERR_X509_OK`).
- `src/maru/source/c/maru_ta.c` (replaces `maru_ta_isrg.c`): two trust anchors — the local test root
  `CN=maru-test` and the real CA `ISRG Root X1` (extracted from `/etc/ssl/certs/ca-certificates.crt`,
  converted with `brssl ta`).
- `src/maru/source/platforms/linux/streams.l`: vm-function bindings `mb-dns-resolve`,
  `mb-dns-server`, `mb-dns-port`, `mb-tls-host`, `mb-tls-x509`.
- `src/agent/agent.l`: `(dlm 'https-host host port path strip)` — resolve host, set SNI/Host, fetch,
  check `x509`, ingest sentences (HTML-clean + sentence split when strip=1); provenance recorded twice:
  structured `pv-sources` entry and a flat-string journal `pv-prov` persisted by `:save`/`:load`
  (`(dlm 'provenance)` returns it). New boundary check in `src/dlm/boundary.l` requires string host and
  path.
- `tools/dns_server.py`: local UDP DNS A responder for offline gates.
- Evidence: `src/agent/test_https_host.l`, `test_https_wrong.l`, `test_net_host.l`; gates in
  `verify_tls.sh` (`V0526-HOST`) and new `verify_net.sh` (`V0526-NET`, needs outbound network).

## Measured (observed)
- Local: DNS `maru-test` -> 127.0.0.1 resolves through the Maru resolver; fetch
  `(https host maru-test ip 2130706433 bytes 169 x509 32 lines 6 ok 4 other 2 atoms 3)`,
  `alice` fact derived true; hostname mismatch `wrong.local` is rejected
  `(https tls-fail 56 x509 56 ...)` (56 = `BR_ERR_X509_BAD_SERVER_NAME`), zero facts ingested;
  provenance entries = 2 (ok + tls-fail).
- Real network (`verify_net.sh`): `(https host raw.githubusercontent.com ip 3116854405 bytes 919
  x509 32 lines 26 ok 0 other 26 atoms 0)` — DNS over UDP to the configured resolver, TLS chain
  validated against ISRG Root X1, provenance journal entry
  `ok raw.githubusercontent.com <ip> /octocat/Hello-World/master/README 443 919 32 <epoch> 26 0`;
  survives `:save`/`:load`.
- Suites: `verify_tls.sh` -> `V0526-TLS-ALL-PASS`; `verify_all.sh` -> exit 0,
  `V0526-ALL-SUITES-PASS` (agent 75 gates + offline + TLS + lang + secrets + self-host gen 1);
  `verify_net.sh` -> `V0526-NET PASS`.

## Limits / not yet
- Criterion 2 is still open: the fetched README ingests `ok 0 other 26` — the reduced template reader
  does not accept markdown/code prose. That is the next work item.
- DNS: IPv4 A only, first A record, no EDNS, single nameserver line, no retry/truncation handling.
- Trust anchor list has 2 anchors (local test root + ISRG Root X1); other public CAs would need their
  DN/key added the same way.
- Provenance journal entries are space-joined strings (paths with spaces would be ambiguous).
