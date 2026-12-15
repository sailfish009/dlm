# dlm 0.0456 — BearSSL inside the freestanding Maru image

BearSSL was built from source, without libc and without TLS support, and linked
into the Maru image. Three primitives are now callable from Lisp and are checked
against references that the gate recomputes each run.

## What runs
    @@BS-HMAC    f7bc83f4...3cd8@@   = python hmac.new(b'key', msg, sha256)
    @@BS-SHA-BR  ba7816bf...15ad@@   = coreutils sha256("abc")
    @@BS-SHA-SHIM ba7816bf...15ad@@  = 0.0455 self-contained SHA-256 (same input)
    @@BS-AES     5c689426...dec1@@   = openssl enc -aes-256-ctr

All wrapper functions take two or more arguments and return results **by value**
(one byte per call), because 0.0455 showed that `<data>` arguments are copied into
vm-functions and cannot be written back.

## Build shape
    clang -O2 -ffreestanding -fno-stack-protector -fno-builtin -mstackrealign
    sources: hash/sha2small, hash/dig_size, mac/hmac,
             symcipher/{aes_common,aes_ct,aes_ct_ctr,aes_ct_enc,
                        aes_big_enc,aes_big_ctr,aes_ct64,aes_ct64_ctr,aes_ct64_enc},
             int/*, codec/*

`config.h` disables `BR_USE_{UNIX_TIME,GETENTROPY,URANDOM,WIN32_RAND,RDRAND}`, so
the archive needs no clock, no entropy source and no libc beyond `memcpy`/`memset`,
which the 0.0455 shim supplies.

## The bug that cost the most: stack alignment
Every AES entry point crashed (SIGSEGV) while HMAC worked. Bisection inside the
library: `br_aes_S[0]` read fine (99), `br_aes_keysched` returned correctly (3),
and three independent AES implementations (`aes_ct`, `aes_big`, `aes_ct64`) all
died at init. Adding `-mstackrealign` to the BearSSL objects fixed all three at
once, so the fault was stack alignment across the Maru call boundary rather than
anything AES-specific. HMAC and SHA-256 happened to avoid aligned SSE accesses.

## What this does and does not mean
This is a primitive foothold: hashing, MAC and a stream cipher work inside Maru
with no libc, verified against external references. It is **not** TLS. There is no
handshake, no record layer, no certificate parsing or validation, and no entropy
plumbing into BearSSL's RNG (entropy still comes from `/dev/urandom` through
`file-read-byte`).

## Gates
`verify_agent.sh` runs 30 gates. G-BEARSSL recomputes all three references at run
time, so a stale constant cannot hide a regression.
