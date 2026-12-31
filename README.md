# DLM v0.0910 - native Maru deductive-learning stack

DLM (Deductive Logic Model) is a local, CPU-only deductive-learning stack built
on native Maru (`maru_v0.0034`). It runs without a GPU, PyTorch, or model
weights in the DLM tree. The current release combines a clean web-only runtime,
a Knowledge IR (K-IR) memory module, and an MNIST web-code memory module.

Latest working tree: `/research/dlm_v0.0910`
Base runtime: `/research/BACKUP/maru_v0.0034/runtime/maru-socket`

## Current release snapshot (v0.0910)

- `v0.0910` keeps the `v0.0909` tree and adds two clean files:
  - `src/dlm/mnist_code_0910.l`
  - `tools/mnist_code_0910.sh`
- The clean wrapper is shell-only and Python-free. It loads the clean channel
  files (`util.l`, `web_only_prelude_0906.l`, `dialogue_policy.l`) plus
  `web_only_runtime_0906.l`, `kir_0909.l`, and `mnist_code_0910.l`.
- The runtime is web-derived and evidence-oriented. No hand-authored dialogue
  answers, persona templates, or fallback lines are loaded by the clean
  wrappers. Kernel and Lean verification remain the proof authority; empirical
  retrieval and execution scores are measurements only.

## Latest experiments

### DLM REPL MNIST request image

![DLM REPL English MNIST request and generated Python code](assets/mnist_repl_0910.png)

The image shows an actual recorded DLM v0.0910 native Maru REPL session. The
English request asks for Python code using scikit-learn to train an MLP
classifier on MNIST. The REPL returns the `:mcask` selection result with
provenance (`sklearn_plot_mnist_filters`, score 8, source URL, license, code
SHA), then returns the web-derived program through `:mccode`. The response
base64 is decoded by the client, its SHA-256 is verified against the DLM
`code_sha256`, and the resulting program trains on real MNIST data with
training score 0.986429 and test score 0.953061. The base64 payload is
truncated for display in the screenshot; the full response is preserved in
`/research/mnistcode_v0.0005/out/repl_0910_trace.txt`. The infographic version
remains at `assets/mnist_code_0910.png` as a supplemental summary.

### MNIST web-code memory (v0.0910)

Public MNIST web sources (PyTorch example, Keras convnet example, scikit-learn
MNIST MLP example, TensorFlow quickstart notebook, and related docs/licenses)
were fetched with URL, license, and SHA-256 provenance. Four Python programs
were auto-extracted verbatim into a sharded program-memory pack under
`/research/models/DLM_mnist_code_0002/`.

Native commands:

- `:mcverify <dir> <manifest> <manifest_sha> <schema_sha> <corpus_sha> <programs> <pages>`
  verifies manifest, schema, index, and corpus hashes.
- `:mcload <dir> <manifest>` loads the program index and corpus binding.
- `:mcstatus` reports loaded program/page counts and corpus SHA.
- `:mcask <prompt>` ranks web programs by lexical token overlap and returns
  `program_id`, title, source URL, license, code SHA, record SHA, score, and
  matched tokens. It abstains when no web program matches.
- `:mccode <program_id>` returns the selected web-derived Python program as
  base64 with its SHA-256 record and code bindings.

Measured results from `/research/mnistcode_v0.0005`:

- Scripted 5-prompt evaluation: cold abstain 5/5, learned selection oracle
  5/5, returned-code syntax 4/4, deterministic replay equal.
- Real MNIST execution: the generated scikit-learn MLP program ran to
  completion with training score 0.986429 and test score 0.953061. PyTorch
  code failed on missing `torchvision`; Keras code failed on missing `keras`.
- Natural-language evaluation (9 prompts, including 3 Korean prompts): cold
  abstain 9/9, learned code return 8/8 relevant prompts, irrelevant prompt
  abstained, oracle relevance 7/8, learned relevance 0.875 versus random
  baseline 0.5689. Korean scikit-learn prompt executed successfully with test
  score 0.953061; generic Korean prompts matched only the ASCII token `MNIST`
  (score 1), tied deterministically to the TensorFlow notebook, and failed at
  runtime because `tensorflow` is not installed.
- Controls: tampered manifest was detected natively, reversed-line code failed
  syntax, cold/no-load prompts abstained, and the final audit passed 16/16
  checks. Report: `/research/mnistcode_FINAL_REPORT.txt`.

This module is extractive web-code memory. It selects and returns programs
present in the fetched web corpus. Novel Python program synthesis and Korean
semantic understanding remain outside the observed capability.

### Knowledge IR (K-IR, v0.0909)

`src/dlm/kir_0909.l` implements a typed, provenance-bound Knowledge IR over web-derived records stored under `/research/models/DLM_kir_0001/`:
11,773 records total (evidence 6,595, fact 4,926, definition 153, schema 15,
latent Q16 32-dimensional 84). S1-prefixed records were excluded.

Native commands include:

- `:kirverify`, `:kirload`, `:kirstatus`
- `:kirquery <record_id>`, `:kirfind <subject_key_sha>`
- `:kirloadlat <q16_table>`, `:kirsim <id1> <id2>`
- `:kirassert <record_id>`, `:kirretract <record_id>`, `:kirreplay`
- `:kirprove <record_id>` (abstains with `reason=no_kernel_proof`; proof
  promotion requires kernel/Lean verification)

Verified results from `/research/kir_v0.0005`: 16/16 final audit checks,
11,773 records, 3,875 shards, event hash chain valid, tamper at sequence 101
detected, source revalidation 11,773 -> 6,595 -> 11,773, native query and
latent Q16 parity, deterministic replay, and zero false proofs. Report:
`/research/kir_FINAL_REPORT.txt`.

### Clean web-only runtime and web corpus (v0.0906-v0.0908)

- `v0.0906`: clean web-only dialogue runtime loaded from
  `channel_guide_webonly_0906.lst`; cold runtime abstains; no authored
  persona/store/proof-pattern modules loaded. Report: `/research/webclean_FINAL_REPORT.txt`.
- `v0.0907`: web corpus retrieval pack
  `/research/models/DLM_web_corpus_0191_0907/` with 191 pages, 6,595 spans,
  80,419 cloze entries; commands `:wcverify`, `:wcload`, `:wcstatus`,
  `:wccloze`, `:wcpage`, `:wcquote`. Report:
  `/research/natdial_FINAL_REPORT.txt`.
- `v0.0908`: span citation command `:wccite`; natural-dialogue evaluation
  showed exact corpus span citation 6/6 with provenance 6/6; the response
  remained a retrieved span with limited dialogue quality.

### Earlier Turing and policy line (v0.0875-v0.0905)

The earlier line introduced the typed four-stage language path, proof-carrying
experience, dialogue state, and web-learning experiments. Representative
results are retained in the release notes and root reports:

- `turing_v0.0005`: knowledge-dialogue integration; scripted table integration
  20/20 exact and 18/18 cited; live paired blind dialogue remained observed as
  machine-like with low human-likeness.
- `dedpol_v0.0005`: S1 decomposition policy features showed no held-out gain
  over lexical metadata baseline; promoted=false.
- `dedref_v0.0005`: reflected-state policy also remained below lexical-only
  baseline; promoted=false.
- `webturing_v0.0005` and `webclean_v0.0005`: web-learning arms remained
  negative on live human-likeness while clean runtime abstention and provenance
  behaved deterministically.
- S1 weight/decomposition experiments ended; clean web runtime, K-IR, and
  MNIST web-code memory do not load S1 weight modules or S1 store records.

## Architecture map for v0.0910

Core clean runtime and modules used by the latest wrappers:

- `src/dlm/util.l` - native utility functions.
- `src/dlm/web_only_prelude_0906.l` - clean prelude and command dispatch globals.
- `src/dlm/dialogue_policy.l` - generic web-learning index (`:dlpask`,
  `:dlpload`, `:dlpstatus`).
- `src/dlm/web_only_runtime_0906.l` - clean `:rtalk` abstain/web-learned
  response runtime; no authored fallback.
- `src/agent/run_grammar.l` - Maru command dispatcher.
- `src/dlm/web_corpus_0907.l` - sharded web corpus lookup.
- `src/dlm/web_cite_0908.l` - corpus span citation.
- `src/dlm/kir_0909.l` - typed K-IR, sharded records, Q16 latent similarity,
  event chain, and kernel-gated prove abstention.
- `src/dlm/mnist_code_0910.l` - web-derived MNIST code memory and lexical
  prompt selection.

Historical modules remain under `src/dlm/` for earlier release trees and
archived audits. The clean wrappers explicitly list the files they load.

## Verification commands

The latest experiment-level monitor commands are shell-based and externally
rerunnable from `/research`:

```bash
cd /research && bash /research/mnistcode_final_verify.sh
# checks 16 / 16 fails []
# G-MNISTCODE-FINAL-0005 PASS
# MNISTCODE-V0005-ALL-PASS

cd /research && bash /research/kir_final_verify.sh
# checks 16 / 16 fails []
# G-KIR-FINAL-0005 PASS
# KIR-V0005-ALL-PASS

cd /research/mnistcode_v0.0003 && bash verify.sh
# 14/14 PASS; includes fresh MNIST execution

cd /research/mnistcode_v0.0004 && bash verify.sh
# 14/14 PASS; natural-language and Korean prompt checks
```

Preserved experiment artifacts include `/research/mnistcode_v0.0001` through
`/research/mnistcode_v0.0005`, `/research/kir_v0.0001` through
`/research/kir_v0.0005`, `/research/models/DLM_kir_0001`, and
`/research/models/DLM_mnist_code_0002`.

## Constraints and honest limitations

- Proof authority is the kernel/Lean boundary only. K-IR `:kirprove` abstains
  for all current records because no kernel/Lean proof exists; `false_proof=0`
  and `proof_claims=0` are recorded in the experiment audits.
- Web-derived evidence, facts, definitions, schema records, and code programs
  are defeasible web data, not axioms.
- K-IR currently has zero `qkv`, `rule`, `exception`, and `policy` records;
  latent similarity uses 84 web `latent_action` Q16 vectors only.
- The MNIST code memory contains four fetched programs and uses lexical token
  overlap. It is not a general code generator; framework phrasing and generic
  Korean prompts can mis-rank or tie. PyTorch, TensorFlow, and Keras code could
  not execute because those dependencies are not installed in the host.
- No raw model weights, checkpoints, or S1 weight modules are stored in the
  clean DLM tree or experiment packs.
- Earlier release notes under `docs/release-08xx.md` remain historical
  documents. This README reflects the current `v0.0910` working tree as of the
  final MNIST web-code memory audit.

## Documentation note

This README was refreshed in English after the v0.0910 experiments to describe
the current tree. Experiment audits treat this README as a documentation-only
change; runtime source and data files remain unchanged.
