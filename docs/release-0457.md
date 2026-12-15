# dlm 0.0457 — BearSSL's DRBG driven by Maru entropy

The record layer needs a PRNG. This release wires BearSSL's HMAC-DRBG to entropy
that Maru collects, under the constraints 0.0455 established: values cross the
boundary, never buffers.

## Path
    /dev/urandom --file-read-byte--> Maru bytes --> (mb-rng-seed block 32)
    --> br_hmac_drbg_init(seed) --(mb-rng-gen 32)--> br_hmac_drbg_generate
    --> (mb-rng-byte i 0) --> Maru reads the digest back byte by byte

Seeding happens from a Maru-owned block, so the C side only ever *reads* it
(`<data>` copies are readable; writes are lost).

## Measured
    seed A, first  init -> 7106650d65097cd960f4d517624d058f6975621cf12c1a3f2d31ec8b277284d4
    seed A, second init -> 7106650d65097cd960f4d517624d058f6975621cf12c1a3f2d31ec8b277284d4
    seed B, first  init -> 885e9c9f8e7882f0061768313301db91205cc79190f7c72a43d8d071dba6a3a1
    /dev/urandom seed   -> 117d3059...  (differs per run)

Same seed reproduces exactly, a different seed diverges, and no output is all
zero. The DRBG state set by the seed fully determines the stream, which is what a
later handshake transcript will depend on.

## Gates
`verify_agent.sh` runs 31 gates. G-RNG extracts the four hex strings and asserts
reproduction, divergence and non-degeneracy as three separate conditions, so a
failure names which property broke.

## Boundaries
Entropy still enters through `/dev/urandom` and nothing reseeds periodically; the
DRBG is initialised once per seed call. There is no fork-safety handling, no
prediction resistance (`br_hmac_drbg_set_prediction_resistance` is not wired), and
no record layer yet: `br_ssl_engine` is not instantiated.
