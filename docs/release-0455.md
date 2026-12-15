# dlm 0.0455 — linking C into the freestanding image, and what it cost

Maru's binary is statically linked and freestanding (`-Bstatic -nostdlib`, no libc,
`ldd` reports "not a dynamic executable"). This release establishes whether a
vetted C crypto library can be called from it, which the earlier TLS discussion
assumed. Three things were measured; two assumptions broke.

## What works
`define-C-function` plus an extra object on the link line (the mechanism already
used by `array_view_join.c`) reaches Maru:

    (define-C-function c-maru-probe4 long maru_probe4 (long long long))

    @@CR-PROBE 206@@          ; maru_probe4(1,2,3) = 1+2+3+200

SHA-256 output is byte-identical to coreutils, checked at gate time rather than
against a stored constant:

    @@CR-SHA-ABC  ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad@@
    @@CR-SHA-EMPTY e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855@@

Entropy comes from `/dev/urandom` through `file-read-byte`; two 8-byte draws differ
and are non-zero.

## What broke (recorded, not smoothed over)
**1. The distro crypto archive cannot be linked.** `libmbedcrypto.a` objects carry
stack protector references to `%fs:0x28`, i.e. TLS. Maru's image has no TCB, so
every call faults: `maru_probe2(0..3)` all core-dumped while the identical symbol
ran correctly in a dynamically linked host test. SHA-256 is therefore a
self-contained C implementation compiled with `-fno-stack-protector`, no TLS, no
libc. It is a **foothold, not a security artifact**: no constant-time guarantees,
so it must not be used for TLS or signature verification.

**2. `<data>` arguments are copied into vm-functions.** A C function that writes
into a Maru buffer has no effect: after `maru_fill(block,4)` the C side read back
`160,161` while Maru read `0,0` from the same address. Reads work (`C-PEEK` matched
`memory-block/at`), writes do not. `sock-random` (getrandom) returned 32 zero bytes
for the same reason. Results must be returned **by value**; the digest is pulled one
byte at a time, and entropy goes through a file descriptor instead of a buffer.

**3. Single-argument C calls are broken.** A two-argument function returns
correctly (103), a three-argument function returns correctly (206), and every
one-argument call — including a function that only returns a constant — core-dumps.
C wrappers are therefore written to take at least two arguments.

## Gates
`verify_agent.sh` runs 29 gates. G-CRYPTO asserts the ABI probe value, both digests
against `sha256sum` computed in the shell, and that the entropy draws differ.

## Consequence for TLS
Calling C from Maru works. The blockers are now precise: any candidate crypto
library must build without TLS and without libc, its output path must be
value-based, and its API must not require writing into caller buffers. BearSSL
with a ported platform layer fits; a distro archive does not.
