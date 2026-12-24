# dlm v0.0680

`dlm` is a deductive-learning workbench built on the external Maru Lisp
runtime/compiler. Knowledge lives as facts, rules, prohibitions, proofs,
weighted axioms, and proof certificates; updates are checked by a logical
kernel or an external verifier and can be retracted, invalidated, and
revalidated.

## Latest state (v0.0680)

### Runtime and language bridge

- Default external Maru runtime is now `/research/maru_v0.0028`
  (`tools/maru_runtime.py`, `tools/maru_env.sh`). The Maru core source
  `src/maru/source/veir-ir.l` is loaded from the Maru channel; DLM's
  `src/dlm/veir_core.l` is a thin REPL adapter over its API.
- **Dual NL + Maru REPL bridge** (`src/dlm/dual_repl.l`,
  `src/agent/dual_repl_run.l`): text commands
  `:dualreset`, `:dualcodelearn`, `:code`, `:codeload`, `:dualobserve`,
  `:explain`, `:talk`, `:dualapply`, `:dualstatus`.
  The bridge includes learned code templates, multi-slot numeric patterns,
  learned number words, conversational code-task generation/editing,
  an in-REPL bounded Maru evaluator (`let`, `let*`, recursion, `cond`,
  `and`, `or`, arithmetic, lists, fuel/ub errors), session memory summary,
  and web-cycle/grounded `:talk` routes.
- **Prompt-conditioned response selection** (`meow_deduce.l`): top-5
  learned category sentences selected deterministically by prompt hash;
  on the 38 MeowLLM evaluation prompts, observed 33/38 unique responses,
  weak/strict 34/38 (89.5%), category 28/30. The strict metric is a
  derived non-vacuous gate; the MeowLLM weak rule alone accepts a constant
  `"hello."` (100%).
- **MeowLLM checkpoint comparison** (v0.0644): DLM REPL learner reached
  weak/strict 36/38 (94.7%) vs MeowLLM `best.pt` sampling mean weak
  84.5% / strict 74.7%; DLM had lower free-form diversity (15–33 unique
  outputs vs 38/38).

### Deductive proof-support integral

- `src/dlm/proof_integral.l` implements bounded all-proof enumeration and
  provenance-semiring support sums:
  `P(q) = Σ_{π⊢q} Π weights`, with single-proof comparison, rule-order
  invariance checks, retraction deltas, scaled Shapley values, full
  Möbius transforms, and subset retraction.
- Extensions cover ground propositional Horn, range-restricted
  first-order Horn with variables, and existential body variables via
  finite grounding (`data/proof_integral_*_theory.tsv`).
- Commands: `:pintload`, `:pintquery`, `:pintcredit`, `:pintretract`,
  `:pintstatus`, `:pintreset`, plus Meow bridges:
  - `:pintmeow`, `:pintmeowsent`, `:pintmeowrank`, `:pintmeowrepair`,
    `:pintmeowblock`, `:pintmeowresetblocks`.
  - On Meow cue theories, normalized proof integral matched the inductive
    classifier score on all 38 prompts (28/30 vs raw 20/30); local
    retraction repair produced certified minimal cuts for the two failed
    prompts (1 and 4 retractions).

### Externally verified web axioms

- `src/dlm/web_axioms.l` maintains a verified axiom store:
  `:waxloadcand`, `:waxwritelean`, `:waxaccumulate`, `:waxbuild`,
  `:waxcredit`, `:waxsave`, `:waxload`, `:waxstatus`, `:waxreset`,
  `:waxdrop`.
- Web sources are cached with URL, fetch time and SHA-256 under
  `data/web_axioms_cache/`:
  - simple.wikipedia `Multiplication_table` (441 equations),
  - `Addition_table` template (110 equations),
  - `Multiplication`, `Addition`, `Associative_property`,
    `Commutative_property`, `Distributive_property` extracts (6 laws:
    `ax_mul_comm`, `ax_add_comm`, `ax_add_assoc`, `ax_mul_assoc`,
    `ax_mul_distrib_left`, `ax_mul_distrib_right`).
- DLM writes Lean theorem files (`out/law_proofs.lean`,
  `out/add_table_proofs.lean`, `out/axiom_proofs.lean`) and only admits
  rows whose external **Lean 4.37.1** certificate has exit 0,
  `verifier=lean`, matching statement and nonempty proof-file hash.
  The current accumulated store is `out/verified_axioms_v3.tsv` with
  **557 verified rows** (551 table facts + 6 laws).
- Tampered `6*7=41` is rejected by Lean and never admitted; accumulation
  rounds increase proof counts (`has_product 12`: 6→12), and retracting
  `ax_mul_comm`/`ax_add_assoc` reduces support and invalidates dependent
  certificates.
- Multi-source provenance `data/axiom_provenance.tsv` records 9 rows
  across cached pages. `:rwprov` + `:rwbuildcorrob` creates alternative
  proof paths per source; a `compose_add` certificate has 4 proofs from
  2×2 source combinations, with asymmetric Shapley/Möbius credits.

### VeIR-compatible IR and learned rewrite lemmas

- Maru v0.0028 owns the IR engine: `src/maru/source/veir-ir.l` provides
  function/block/operation/SSA records, block arguments, branch operands,
  MLIR-like parser/printer, verifier (terminators, dominance, types,
  branch arity/type), fuel/ub interpreter, and fold pass.
- DLM `src/dlm/veir_rewrite.l` adds:
  - `:rwlearn` — lifts verified web properties into 6 IR rewrite lemmas
    (`lem_add_comm`, `lem_add_assoc`, `lem_mul_comm`, `lem_mul_assoc`,
    `lem_mul_distrib_left`, `lem_mul_distrib_right`) with claim/hash/
    verifier provenance;
  - `:rwcheck`, `:rwapply`, `:rwtrace`, `:rwsave`, `:rwload`, `:rwreset`;
  - `:rwderive` — term extraction from VeIR IR functions and bounded
    oriented rewrite search to polynomial canonical form
    (`add`/`mul` AC + distributivity); every derivation path records its
    lemma sequence;
  - `:rwbuildsupport`, `:rwbuildcompose`, `:rwbuildderiv` — ground
    proof theories for lemma support, composition, and all derivation
    paths; `:pintquery`/`:pintcredit` give path counts and exact
    Shapley/Möbius credits;
  - `:veirfoldc`/`:veircertcheck`/`:veircertlist` — certified fold backed
    by verified web table axioms;
  - `:rwfirstproof` — reports first `p-prove` fact dependencies;
  - `:rvcert ID single|multi`, `:rvrevalidate`, `:rvcerts`, `:rvsave`,
    `:rvload` — cached rewrite certificate lifecycle:
    - `multi` certificates hold all proof paths and revalidate to an
      alternate source path after one source retraction;
    - `single` certificates hold one proof dependency and become invalid
      when that fact is removed.
- Representative observed results:
  - `rewrite_proof.mlir` `((a+b)+(d+c))`: 2 paths, 2 proofs/integral 2;
  - `rewrite_mixed.mlir` `((a+b)+(d*c))`: 2 paths, 2 proofs/integral 2;
  - `rewrite_distrib.mlir` `a*(b*c+d)`: 2 paths, 2 proofs/integral 2;
  - `compose_add` corroboration: 4 proofs, n=8 asymmetric Shapley
    `[26208,16128,16128,18144,16128,18144,16128,34272]`, sum 161280;
  - after retracting `fact_source_add_page`, the multi certificate is
    `revalidated` with 1 proof while the single certificate is `invalid`;
  - after retracting additional `fact_source_comm_page`, both are
    `invalid` with 0 proofs; fresh persistence reload restores valid
    4/1 certificates.
- **Maru self-host maintained**: Maru v0.0028 gate
  `G-MARU-VEIR-IR-CORE PASS` and self-host fixed point generation 2 pass
  with `veir-ir.l` included in the compiler image.

### Retained earlier capabilities

Kernel facts/rules/prohibitions, basis cells, axiom dialogue/revision,
proof graphs, native LLVM-IR lexer/parser/repair/undef/CFG/emitter causal
model and CEGIS transfer, cached/active web learning, language-rule
completion, and Maru token/structure/evaluation-outcome learning remain in
the tree.

## Quick start

Requirements: bash, Python 3, and the external Maru runtime tree at
`/research/maru_v0.0028` (override with `MARU_ROOT`/`MARU_RUNTIME`).

```bash
cd /research/dlm_v0.0679
export MARU_ROOT=/research/maru_v0.0028
source tools/maru_env.sh

./repl.sh                      # English / :command REPL on Maru runtime
python3 tools/run_rewrite_cert_bench.py   # v0.0680 targeted gate
python3 tools/run_web_provenance_bench.py # v0.0679 gate
python3 tools/run_veir_law_bench.py       # v0.0678 gate
```

The full historical `verify_agent.sh` suite (~1 hour+) has not been rerun
since v0.0610; each later release used its targeted gate and independent
oracles. The latest targeted gates are recorded in
`out/final_verify_0680.txt`, `out/final_verify_0679.txt`, and earlier
`out/final_verify_*.txt` files.

## Repository layout

- `src/dlm/` — kernel and reasoning (`logic.l`, `proof.l`, `deduce.l`,
  `neg.l`, `meta.l`, `axiom_rev.l`, ...), web modules, language modules,
  dual REPL (`dual_repl.l`), Meow learner (`meow_deduce.l`), proof
  integral (`proof_integral.l`), verified web axiom store
  (`web_axioms.l`), web cycle (`web_cycle.l`), IR adapter
  (`veir_core.l`), and rewrite/certificate layer (`veir_rewrite.l`).
- `src/agent/` — REPL drivers and benchmark runners, including
  `dual_repl_run.l`, `meow_repl_run.l`, and `web_cycle_run.l`.
- `data/` — synthetic/lightweight fixtures plus real cached web data:
  `meow_train_3000.tsv`, `web_axioms_cache/`, `web_axiom_candidates.tsv`,
  `web_axiom_add_candidates.tsv`, `web_axiom_law_candidates.tsv`,
  `axiom_provenance.tsv`, `veir_ir/*.mlir`, `proof_integral_*_theory.tsv`.
- `tools/` — targeted gate/oracle runners (`run_*.py`), Maru runtime
  resolution (`maru_runtime.py`, `maru_env.sh`), web fetch/build helpers,
  and historical audits.
- `out/` — final verify outputs, audit JSON, persisted verified stores
  (`verified_axioms_v2.tsv`, `verified_axioms_v3.tsv`), learned lemmas,
  certificates, and self-host logs.
- `docs/release-0xxx.md`, `00-prereg-0xxx.sh(.sha256)` —
  release records and pre-registrations.
- `channel.lst` — DLM modules loaded on the external Maru runtime.

## Selected milestones

| version | experiment | observed result |
|---|---|---|
| 0.0610 | emitter-transfer held-out | Maru v0016 clean, `unknown=0`, `bad=0`; rules sound on v0015 |
| 0.0617–0.0620 | live web → templates; Maru token learning | 2875 tokens/217 vocab; heldout top1 145/321, top5 211/321; 5 novel forms |
| 0.0643–0.0644 | REPL MeowLLM deductive learner | weak 36/38 (94.7%), strict 36/38; beats checkpoint mean weak 84.5% / strict 74.7% |
| 0.0645–0.0661 | dual NL/Maru REPL | templates, number words, evaluator, web cycle/coref, memory; 33/38 unique responses, strict 34/38 |
| 0.0662–0.0666 | proof-support integral | ground/FO/existential exact vs oracle; order invariance, Shapley/Möbius, retraction |
| 0.0669–0.0671 | external Lean web axioms | Lean 4.37.1 verifies 444→554 rows; bad `6*7=41` rejected; accumulation/retraction/persistence |
| 0.0675–0.0678 | VeIR rewrite lemmas/derivations | 6 learned lemmas; 2-path mixed/distrib derivations; weighted Shapley/Möbius credits; 557 verified axioms |
| 0.0679–0.0680 | multi-source provenance/certificates | compose_add 4 proofs; asymmetric credit; multi cert revalidates 1 proof after source retraction, single cert invalidates |

## Limits

- Web quote → formal theorem mapping is schema-driven; Lean verifies
  formal statements, while natural-language faithfulness remains a trust
  boundary.
- The current VeIR IR subset is straight-line scalar `i1/i32/i64`
  add/mul/compare/branch/block-argument IR; full CFG/region semantics,
  memory, aggregates and full MLIR interop remain future work.
- Rewrite derivation search is bounded-depth and oriented; the proof
  integral sums enumerated rewrite paths rather than proving confluence or
  completeness.
- Proof-integral experiments use small synthetic fixtures and recent
  proofs mostly have unit weights; performance superiority on large,
  real arithmetic/LLVM expression corpora is not yet established.
- Full `verify_agent.sh` regression is not rerun for the latest versions;
  targeted gates and independent Python/Lean oracles are the current
  evidence.
