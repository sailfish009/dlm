# dlm 0.0528 — acceptance criterion 3: basis axiom induced from fetched web observations, held-out verified

## Extraction extended (open_sem.l)
- Comma handling: `os-split` now keeps `,` as its own token; `os-prep` rewrites `X, <appositive>, is ...`
  to `X is ...` and drops leftover commas (`France, officially the French Republic, is ...`).
- `os-term` returns a **list** of atoms per sentence (multi-atom observations): copula sentences also
  emit a binary `in(subj, head)` when the predicate NP contains `in|of|on|at|from` (e.g.
  `country(france)` + `in(france, europe)`; `city(paris)` + `in(paris, france)`).
- `agent.l` `os-ingest-one` inserts every atom of a sentence (fact ids o1, o2, ...), records each
  atom in `pv-obs`.

## Corpus and experiment (real web data, no fixtures)
- `tools/geo_fetch.py` runs Maru `(dlm 'https-open ...)` on 26 simple.wikipedia.org article summaries
  (15 countries, 6 cities, 5 continents/regions; 1.5 s between requests) and writes
  `data/web/geo_0528.jsonl` (atoms per article + provenance line). All fetches verified x509=32;
  every record carries its `open <host> <ip> <path> ...` provenance string.
- `tools/geo_basis.py` (pre-registered rules in its header):
  - fact filter: an atom counts for its article when its first argument equals the article title;
    65 facts / 26 titles, 17 unary and 2 binary predicates (`in`, `have`).
  - target `country(X)`; candidate space: `country(X) :- in(X,Y), Q(Y)` for observed unary Q,
    `country(X) :- in(X,Y)`, `country(X) :- Q(X)`; admission on the training fold requires ≥2
    covered positives, 0 false derivations, and `|Q| ≥ 2`; selection = max coverage, then fewer body
    literals, then lexicographic.
  - held-out: leave-one-article-out folds = the three articles whose in-target is an observed
    `continent` value (Japan, India, China). Each fold induces a rule from the other 25 articles,
    derives on the corpus with the fold's `country` facts withheld, and reports TP/FP/FN.
- Result: every fold induced `country(X) :- in(X,Y), continent(Y)`; aggregate held-out
  **TP 3, FP 0, FN 0**; baselines on the same folds: empty rule 0/0/3, static `in(X,Y)` 3/30/0
  (30 false derivations on cities/continents/regions).
- Kernel check `src/agent/test_geo_kernel.l`: `n-close` with the induced rule derives
  `country(japan)`, `country(india)` and does not derive `country(paris)`, `country(cairo)`.
- Gates: `V0528-BASIS`, `V0528-KERNEL` in `verify_net.sh`; `verify_tls.sh`, `verify_agent.sh`,
  `verify_all.sh` (exit 0, `V0528-ALL-SUITES-PASS`), self-host fixed point gen 1.

## Disclosed limitations
- The raw corpus is noisy (32 of 102 atoms dropped by the title-subject filter, e.g. `in(city,africa)`
  from a mis-parsed sentence; `in(mexico,america)` loses "north"/"south"). The rule `continent(Y)` only
  fires for Asia/Africa because `continent(europe)` was not extracted from the Europe summary.
- Only 3 held-out folds are available under the pre-registered fold definition; the result is small-n.
- The candidate space covers unary heads with one binary body literal; other axiom shapes are untested.
- Extraction precision varies with sentence style (appositives, lists, participles).
