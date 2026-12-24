# dlm v0.0679 — multi-source web provenance corroboration and proof survival

Base: `dlm_v0.0678` 557 verified web axioms + VeIR law derivations;
runtime `MARU_ROOT=/research/maru_v0.0028`.
Prereg: `00-prereg-0679.sh` (`00-prereg-0679.sha256`).
Gate: `G-DLM-WEB-PROVENANCE-SURVIVAL`; suite `V0679-AGENT-ALL-PASS`.

## What was built

- New live cached source: simple.wikipedia `Commutative_property`
  extract (URL/SHA-256 anchored).
- `tools/build_provenance.py` builds `data/axiom_provenance.tsv`
  (7 rows) from cached Addition, Multiplication, Commutative_property,
  Associative_property pages:
  - `ax_add_comm` ← source_add_page + source_comm_page
  - `ax_mul_comm` ← source_mul_page + source_comm_page
  - `ax_add_assoc` ← source_add_page + source_assoc_page
  - `ax_mul_assoc` ← source_assoc_page
  each row carries claim/source/URL/hash/quote.
- `src/dlm/veir_rewrite.l`:
  - `:rwprov PATH` loads provenance rows;
  - `:rwbuildcorrob` builds a ground proof theory with one source fact
    and alternative lemma rules per source for `add_comm` and
    `add_assoc`, plus `compose_add` rule;
  - `:rwfirstproof` reports the fact dependencies of the first
    `p-prove` proof;
  - existing proof-integral :pintquery/:pintcredit/:pintretract used.

## Observed

- provenance 7 rows; all quotes found in cached extracts; source hashes
  match; verified store v3 557 rows.
- `:rwprov` 7; `:rwbuildcorrob` **3 facts / 5 rules / 8 axioms**.
- `compose_add`: **4 proofs / integral 4** (2 `add_comm` sources × 2
  `add_assoc` sources).
- credit `compose_add`: n=8, whole=4, retract
  `[3,2,2,2,2,2,2,4]`, scaled Shapley
  `[26208,16128,16128,18144,16128,18144,16128,34272]` (asymmetric),
  sum `161280=8!×4`, Möbius exact oracle.
- `:rwfirstproof` dependency `ids=fact_source_add_page` (first proof
  uses add_page for both lemmas).
- Retraction:
  - `:pintretract fact_source_add_page` → compose_add **1 proof /
    integral 1**: single first-proof dependency is invalid, while the
    integral retains the alternate-source proof (comm_page + assoc_page);
  - `:pintretract fact_source_comm_page` → compose_add 0 proofs.
- Fresh persistence session (`waxload v3` + `rwprov` + `rwbuildcorrob`)
  reproduces 4 proofs/integral 4.
- Maru v0.0028 selfhost artifact PASS remains.
- Gate **16/16 checks PASS**, ~37 s.

## Limits

- Only `add_comm`/`add_assoc` are expanded into multi-source proof
  alternatives for the compose query; `mul_comm`/`mul_assoc` provenance
  rows are loaded and checked but not included in this query theory.
- Source corroboration measures independent web quotes for formal
  claims; quote-to-formal mapping remains schema-driven.
- `:rwfirstproof` demonstrates single-proof dependency; a full cached
  certificate invalidation/revalidation lifecycle is future work.
