# dlm 0.0458 — HTTPS round trip inside Maru, with certificate validation

Maru has no libc and links statically. This release completes a TLS 1.2 handshake,
validates the server certificate against a pinned anchor, sends an HTTP request
and receives the decrypted response — all inside the Maru process.

## Measured
    arm    trust anchor                      result
    ON     data/tls/cert.pem (CN=maru-test)   ERR 0, response 4096 bytes, prefix "HTTP/"
    OFF    none                               BR_ERR_X509_NOT_TRUSTED (62)

    @@TLS-ON-RET 4096@@
    @@TLS-ON-ERR 0@@
    @@TLS-ON-RESP 4096@@
    @@TLS-ON-PREFIX (72 84 84 80 47)@@      ; "HTTP/"

The server is a local `openssl s_server -tls1_2` presenting a self-signed
certificate valid 2026-12 → 2100; the same certificate is the anchor in the ON arm.
Both arms share identical entropy and clock injection, so the only difference is
the anchor.

## The four bugs that stood in the way
1. **Time base.** `br_x509_minimal_set_time` counts days from **1 January year 0
   AD**, not the Unix epoch (epoch = 719528). Without the offset every certificate
   read as expired (54).
2. **`memmove` overlap.** The 0.0455 shim implemented `memmove` as a forward
   `memcpy`. BearSSL's ASN.1 path moves overlapping buffers, so chain validation
   silently degraded to NOT_TRUSTED while the identical objects linked against
   glibc passed on the host.
3. **`-EAGAIN` treated as end-of-input.** A non-blocking read returning `-EAGAIN`
   ended the record loop, so the client never emitted its own flight. Replaced by
   `poll(fd, POLLIN, 200 ms)`.
4. **Deferred flush.** After `br_ssl_engine_sendapp_ack`, the request sat in the
   engine's output buffer: `SENT` stayed at 332 (handshake only) and the server
   never replied. Calling `br_ssl_engine_flush(&eng, 0)` right after the ack pushed
   the record out — `SENT` 332 → 388, and the response arrived.

Bug 4 is the one that took the longest: the engine reported no error, the state was
`RECVREC|SENDAPP` (12), and the request had been accepted (`APPSENT 35`). Only
instrumenting per-round `sendrec_buf` length and flush count exposed it.

## Verification split
- `verify.sh` — offline, deterministic: `V0458-ALL-PASS`, 31 agent gates.
- `verify_tls.sh` — needs a local server; starts `s_server`, runs one arm, asserts
  `RESP > 0` **and** the `HTTP/` prefix, then restarts and asserts `ERR 62`:
  `V0458-TLS-ALL-PASS`.

An earlier revision of this gate accepted `STATE ∈ [4,7]` and later `APPSENT > 0`;
both were false positives (4 is `RECVREC`, and app-data acceptance is not a
completed round trip). The current gate requires decrypted response bytes.

## Boundaries
- Single pinned certificate: no CA store, no revocation, no hostname policy beyond
  the SNI string compiled into the wrapper.
- The response buffer is 4096 bytes and the request is a fixed `GET / HTTP/1.0`.
- The sandbox clock reads 2026-12, so public certificates appear expired; the gate
  uses a local certificate valid to 2100 to stay deterministic.
- TLS 1.2 only; BearSSL has no TLS 1.3.
