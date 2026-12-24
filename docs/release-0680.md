# dlm v0.0680 — cached rewrite-certificate lifecycle: invalidation and revalidation

Base: `dlm_v0.0679` multi-source web provenance survival; runtime
`MARU_ROOT=/research/maru_v0.0028`.
Prereg: `00-prereg-0680.sh` (`00-prereg-0680.sha256`).
Gate: `G-DLM-REWRITE-CERT-LIFECYCLE`; suite `V0680-AGENT-ALL-PASS`.

## What was built

- Extended `data/axiom_provenance.tsv` from 7 to **9 rows** by adding
  Distributive_property provenance for `ax_mul_distrib_left` and
  `ax_mul_distrib_right`.
- Extended `src/dlm/veir_rewrite.l` with cached certificate lifecycle:
  - `:rvcert ID single|multi` snapshots either the first `p-prove` proof
    (`single`) or all proof-integral paths (`multi`) for `compose_add`,
    recording proof count and fact dependency set;
  - `:rvrevalidate` checks cached certificates against the current proof
    theory:
    - `multi` certificates recompute all current proofs; unchanged =
      `valid`, reduced/changed = `revalidated` with new dependency set,
      none = `invalid`;
    - `single` certificates only check whether their stored dependency
      facts remain; they cannot switch to an alternate proof path;
  - `:rvcerts` lists certificates; `:rvsave`/`:rvload` persist a TSV;
    `:rvreset` clears.
- Retraction uses existing `:pintretract` on source facts.

## Observed

- provenance 9 rows; quotes/hashes match cached pages; store v3 557.
- `:rwbuildcorrob` 3 facts / 5 rules / 8 axioms.
- initial certificates:
  - `cert_compose` multi valid, **4 proofs**, deps
    `{fact_source_add_page, fact_source_assoc_page, fact_source_comm_page}`;
  - `cert_single` single valid, 1 proof, deps `{fact_source_add_page}`.
- after `:pintretract fact_source_add_page`:
  - `cert_compose` → **revalidated, 1 proof**, deps
    `{fact_source_comm_page, fact_source_assoc_page}`;
  - `cert_single` → **invalid, 0** (stored single proof cannot switch
    paths).
- after `:pintretract fact_source_comm_page`:
  - both certificates invalid, 0 proofs.
- fresh persistence session with full v3 store, provenance,
  `rwbuildcorrob`, `rvload`, `rvrevalidate`: `cert_compose` valid 4,
  `cert_single` valid 1; no new `:rvcert` creation.
- Maru v0.0028 selfhost artifact PASS remains.
- Gate **15/15 checks PASS**, ~33 s.

## Limits

- Certificate lifecycle is implemented for `compose_add` corroboration
  certificate in `veir_rewrite.l`; generalization to arbitrary rewrite
  derivation traces is future work.
- `single` certificate deliberately models cached single-proof
  dependency; an actual solver re-search could find an alternate proof,
  which the single certificate layer does not perform.
- Source quote→formal schema remains the trust boundary.
