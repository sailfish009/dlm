# TLS bring-up — status (not a release claim)

`dlm_v0.0457` remains green (`V0457-ALL-PASS`, 31 agent gates). The TLS work below
is unregistered work-in-progress; no gate covers it yet.

## What links
All **294** BearSSL sources compile with
`-ffreestanding -fno-stack-protector -fno-builtin -mstackrealign` and link into the
Maru image (776 KB → 1.15 MB). `src/rand/sysrng.c` is excluded (needs libc
`getentropy/open/read/close`); `br_prng_seeder_system` is stubbed to return no
seeder, and entropy is injected from Maru (`/dev/urandom` → `mb-tls-seed`).

## What works
Host-side, using the same `maru_tls.c`:

    example.com:443, ISRG Root X1 anchor        -> BR_ERR_X509_NOT_TRUSTED (62)
    example.com:443, SSL.com root (real chain)  -> RET 0, ERR 0   (handshake + validation)

The first result is correct: example.com's chain now terminates at Comodo AAA, so
an ISRG pin must fail. Swapping in the actual root made the handshake complete.

## What does not work yet
Inside Maru, `mb-tls-fetch` returns `BR_ERR_X509_EXPIRED (54)` for a certificate
valid from 2026-12 to 2100, even when `br_x509_minimal_set_time` is given an
explicit 2030 timestamp. The same failure reproduces on the host with the same
source, so it is in our wrapper rather than in Maru: the time is not reaching
`br_x509_minimal`. Until that is fixed, no TLS gate can be honest.

## Bugs found on the way (fixed)
- `sy3` placed the third syscall argument in `r10` instead of `rdx`, so `socket()`
  returned `EINVAL` and nothing connected.
- The fetch loop used blocking reads with no wall-clock bound; with `fcntl`
  silently failing it could block for tens of minutes. It now has a 5-second cap
  computed from `clock_gettime`.
- Loopback IP was passed as `0x0100007F` while the packing writes big-endian, so
  the connection went to 1.0.0.127 and timed out. The correct integer for
  127.0.0.1 in this packing is 2130706433.
- The sandbox clock is **2026-12-14**, so real-world certificates look expired.
  A network-based TLS gate would fail for that reason alone; the intended
  deterministic gate uses a local `openssl s_server` with a self-signed
  `CN=maru-test` certificate valid to 2100 (`data/tls/`).

## Next step
Instrument `br_x509_minimal` (or call `br_x509_minimal_set_time` right before
`br_ssl_client_reset` and dump `xc->now`), then add `verify_tls.sh` as a separate,
network/local-server gate that asserts the two-arm contrast: pinned cert →
handshake completes, no anchor → `NOT_TRUSTED`.
