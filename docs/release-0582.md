# DLM v0.0582 — proof-checker hash caches + all 267 small parseable functions proven (509 parsed)

Base: `dlm_v0.0581`. Target IR fixed to
`/research/maru_v0.0006/runtime/maru-socket.ll` SHA
`ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e`.

## Proof-checker performance changes
- SSA definition lookup: 128-bucket array hash table (`ir-defs-buckets`,
  hash over symbol chars) replacing linear `ir-assoc` scans; preserves old
  3-function proof graph hash `1467244232`.
- External signature lookup: hash-bucket cache built lazily from
  `MARU-IR-EXTERNALS`.
- Reachability, predecessor, and successor caches: per-function 128-bucket
  arrays (`ir-reach-cache`, `ir-pred-cache`, `ir-succ-cache`), cleared per
  function; iterative BFS retained.

## Measurement
- Structured parser: **509 / 509** real functions (`parseable=509 total=509`,
  skipped=0 at parser level).
- Proved subset: **all parseable functions with <=60 instructions = 267
  functions / 897 blocks / 6,242 instructions**
  - `ir-build-cmd` ok: **6,589 nodes / 6,647 edges / 5 rules**, hash
    `2731951328`
  - `opt` valid **267/267**
  - proof-vs-opt mismatch **0**
  - proof runtime ~8.5s for selected fixture
- Remaining 242 larger functions were parsed but excluded from the fast proof
  gate; full 509-function proof exceeded 300s runtime.
  Prereg miss recorded:
  `full_509_proof_runtime_exceeded_300s_proof_subset_267_small_functions`.

## Gates
- `G-REAL-IR-SUBSET-PROOF PASS` (267/267 proof, opt 267/267, mismatch 0,
  parseable 509/509, PREREG-MISS full 509 proof runtime)
- maintained all previous gates; suite marker `V0582-AGENT-ALL-PASS`
- prereg: `00-prereg-0582.sh`, `00-prereg-0582.sha256`.

## Honest limits
- Full 509-function proof check still does not complete within 300s; hash
  caching and array buckets were insufficient to bound large-function proof
  cost. 267-function proof subset covers all functions <=60 instructions, but
  242 larger functions (including q16/attention/big evaluator stubs) remain
  unproven in the fast gate.
- Fixture loading itself takes ~25s for the 2.7MB structured S-expression; full
  509 proof measurement is therefore still expensive.
- `:irfullbench` remains Python harness via REPL command; native Maru Lisp port
  of isolation/repair operators still pending.
- Semantic preservation of repair operators remains separately unverified.
