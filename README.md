# DLM v0.0911 - native Maru deductive-learning stack

DLM (Deductive Logic Model) is a local, CPU-only deductive-learning stack built
on native Maru (`maru_v0.0034`). It runs without a GPU, PyTorch, or model
weights in the DLM tree. The latest release combines the v0.0910 clean runtime,
Knowledge IR memory, MNIST web-code memory, and the v0.0911 REPL code-retrieval
integration.

Latest working tree: `/research/dlm_v0.0911`
Base Maru runtime: `/research/BACKUP/maru_v0.0034/runtime/maru-socket`
Verified Maru runtime: `/research/build/media_ir_0001/maru_freestanding/runtime/maru-media-kernels`

## Current release snapshot (v0.0911)

`v0.0911` keeps the `v0.0910` tree and adds the approved REPL code-retrieval
integration:

- `src/dlm/cyclic_0911.l` - cyclic proof certificate checker.
- `src/dlm/nd_0911.l` - Screamer-style nondeterministic core.
- `src/dlm/search_0911.l` - bounded, resumable search state.
- `src/dlm/replcode_0911.l` - final code-retrieval module and certificate gate.
- `channel_guide.lst` - appends exactly the four approved module lines.
- `README.md`, `docs/release-0911.md`, `docs/release-0911-addendum.md`,
  `00-prereg-0911.sh`.

All other v0.0910 files remain byte-identical in the v0.0911 tree. The release
audit is `G-DLM-V00911-REPLCODE` (7/7 checks PASS), report
`/research/dlm_v0.0911_report.txt`, manifest
`/research/dlm_v0.0911_manifest.json`, monitor
`/research/dlm_v0.0911_final_verify.sh`.

The retrieval runtime requires the public material pack
`/research/models/replcode_material_0002` and frozen v4 weights
`/research/models/replcode_material_0004/frozen_weights_0004.txt`. It provides
native commands `:r5load`, `:r5ask`, `:r5certtest`, `:r5assumtest`, `:r5start`,
`:r5resume`, and `:r5status`. Measured result is mixed/limited and extractive:
top-1 exact 122/134, top-K recall 123/129, primary dev 32/32, holdout 24/24,
audit 24/24, abstain 3/3, with 6 diagnostic v1-style acceptance false abstains
and 1 wrong chunk. No novel Python code synthesis is claimed. The cyclic
certificate validates proof/certificate structure and progress, not Python
code semantics.

## Run the DLM REPL

```bash
cd /research/dlm_v0.0911 && ./repl.sh
```

`repl.sh` launches the full v0.0911 guide channel with the textbook-compiled
dialogue experiment module and an interactive chat front-end. Plain English
input supports three native paths:
1. Arithmetic expressions such as `1+2?` or `3*4?` route to DLM's proof-carrying
   arithmetic (`ar-talk` / `:talk`) using `data/maru_number_words.tsv` and
   `data/verified_axioms.tsv`; answers include a VeIR-checked verified-axiom
   proof, and unprovable arithmetic abstains.
2. Scene sentences are stored in dialogue memory; yes/no, What, and Where
   questions are answered by the textbook-compiled dialogue module.
3. General plain input such as `hello` falls back to DLM's own `:rtalk` clean
   runtime. Colon-prefixed lines use normal v0.0911 DLM commands (`:help`,
   `:r5status`, `:quit`, etc.).

Example:

```text
@@DLM-READY dlm-v0.0911-chat@@
DLM REPL v0.0911 - native Maru Lisp, CPU-only
...
hello
DLM> Hello. I am a local symbolic assistant.
1+2?
DLM> 1 plus 2 is 3. I proved it from verified axioms and checked it in VeIR.
The woman likes the happy man under the cat.
MEMORY> scene stored (frames=1)
Does a woman like a happy man?
DLM> Yes, the woman likes the happy man under the cat.
quit
```

The front-end uses the external experiment files
`/research/engdlg_v0.0001/tools/dlg_0001.l` and
`/research/engdlg_v0.0001/tools/dlg_chat_0911.l`; the frozen dialogue model is
`/research/engdlg_v0.0001/out/model_dialogue_0001.txt`. Core v0.0911 source
modules remain unchanged.

## Latest visual snapshot: actual DLM REPL English dialogue capture

![Actual DLM REPL English dialogue capture](assets/Screenshot_2027-01-01_18-33-31.png)

This image is an actual user-captured screenshot of the DLM v0.0911 REPL English
dialogue session. The session runs through `./repl.sh`, which loads the full
v0.0911 `channel_guide.lst` plus the textbook-compiled dialogue experiment
module (`/research/engdlg_v0.0001/tools/dlg_0001.l`) and chat front-end
(`/research/engdlg_v0.0001/tools/dlg_chat_0911.l`). The module is external to
the byte-frozen v0.0911 core release. Plain English input is handled by native
DLM REPL/Maru Lisp paths:

- arithmetic expressions such as `1+2?` use DLM's proof-carrying arithmetic
  (`data/maru_number_words.tsv`, `data/verified_axioms.tsv`) with VeIR checking;
- scene sentences are parsed into dialogue memory, and yes/no, What-object, and
  Where-location questions generate full English responses from the
  textbook-compiled grammar, lexicon, semantic maps, and response style;
- general plain input such as `hello` falls back to DLM's own `:rtalk` clean
  runtime; colon-prefixed lines remain the normal v0.0911 DLM commands.

The original user capture is also preserved at
`/research/Screenshot_2027-01-01_18-33-31.png`; the copied asset path is
`assets/Screenshot_2027-01-01_18-33-31.png`.

Dialogue experiment summary (`engdlg_v0.0001`): native DLM REPL/Maru Lisp
compiled a dialogue textbook (`10` word classes, `29` words, `8` CFG rules,
`32` semantic paths, `3` DSTART entries, `NEGS` negative start, `4` dialogue
style keys) from a raw textbook file. Evaluation over 32 dialogue sessions
(208 rows: 80 scene rows + 128 question turns) produced 128/128 responses that
passed the independent host oracle's five structural naturalness criteria:
grammar, semantic answer correctness, dialogue-act appropriateness, surface
format, and memory/context use (dev 32/32, holdout 48/48, audit 48/48). This is
a controlled micro-English structural rubric result; human naturalness,
open-world dialogue, and LLM replacement are not claimed. Full result:
`/research/engdlg_v0.0001_report.txt` and
`/research/engdlg_v0.0001/docs/RESULT.md`.

## Prior modules retained in v0.0911

### Knowledge IR (K-IR, v0.0909)

`src/dlm/kir_0909.l` implements a typed, provenance-bound Knowledge IR over
web-derived records under `/research/models/DLM_kir_0001/`: 11,773 records
(evidence 6,595; fact 4,926; definition 153; schema 15; latent Q16 84).
Commands include `:kirverify`, `:kirload`, `:kirstatus`, `:kirquery`, `:kirfind`,
`:kirloadlat`, `:kirsim`, `:kirassert`, `:kirretract`, `:kirreplay`, and
`:kirprove`. `:kirprove` abstains with `reason=no_kernel_proof`; kernel/Lean
verification remains the proof authority. Verified result: 16/16 final audit
checks, 3,875 shards, event hash chain valid, tamper detected, source
revalidation and native query/latent parity PASS, zero false proofs.

### MNIST web-code memory (v0.0910)

`src/dlm/mnist_code_0910.l` stores four verbatim web-derived Python programs
with URL, license, SHA-256 provenance, and lexical prompt ranking. Commands:
`:mcverify`, `:mcload`, `:mcstatus`, `:mcask`, `:mccode`. Measured results:
learnt selection oracle 5/5; returned-code syntax 4/4; real MNIST execution
with scikit-learn MLP training score 0.986429 and test score 0.953061; 9-prompt
natural-language evaluation with Korean prompts, cold abstain 9/9, irrelevant
prompt abstained. The module is extractive web-code memory; novel synthesis
and Korean semantic understanding are not claimed. Historical screenshot:
`assets/mnist_repl_0910.png`.

### Clean web-only runtime (v0.0906-v0.0908)

`channel_guide_webonly_0906.lst` loads the clean web-only runtime; cold runtime
abstains and no authored persona/store/proof-pattern modules are loaded. The
web corpus pack `/research/models/DLM_web_corpus_0191_0907/` contains 191
pages, 6,595 spans, and 80,419 cloze entries. Commands include `:wcverify`,
`:wcload`, `:wcstatus`, `:wccloze`, `:wcpage`, `:wcquote`, and `:wccite`.
Observed dialogue quality remained limited to retrieved spans.

## Architecture map for v0.0911

Core clean runtime and latest modules:

- `src/dlm/util.l` - native utility functions.
- `src/dlm/web_only_prelude_0906.l` - clean prelude and command dispatch.
- `src/dlm/dialogue_policy.l` - generic web-learning index.
- `src/dlm/web_only_runtime_0906.l` - clean `:rtalk` abstain/web-learned runtime.
- `src/dlm/web_corpus_0907.l` and `src/dlm/web_cite_0908.l` - web corpus lookup/citation.
- `src/dlm/kir_0909.l` - typed Knowledge IR and kernel-gated prove abstention.
- `src/dlm/mnist_code_0910.l` - extracted web-code memory.
- `src/dlm/cyclic_0911.l`, `nd_0911.l`, `search_0911.l`, `replcode_0911.l` - v0.0911 code-retrieval integration.
- `src/agent/run_grammar.l` - Maru command dispatcher.
- `channel_guide.lst` - full v0.0911 channel list.
- External dialogue showcase module (not part of v0.0911 core):
  `/research/engdlg_v0.0001/tools/dlg_0001.l` plus textbook
  `/research/models/engdlg_textbook_0001/textbook.txt` and frozen model
  `/research/engdlg_v0.0001/out/model_dialogue_0001.txt`.

## Verification commands

Run the latest v0.0911 release monitor from `/research`:

```bash
cd /research && bash /research/dlm_v0.0911_final_verify.sh
# G-DLM-V00911-REPLCODE PASS
# DLM-V0911-MONITOR-CHECK PASS
```

Run the dialogue experiment monitor from `/research`:

```bash
cd /research && bash /research/engdlg_final_verify.sh
# 22/22 pack, 32/32 verifier, 128/128 naturalness rubric, fresh replay PASS
# ENGDLG-MONITOR-CHECK PASS
```

Earlier retained monitors:

```bash
cd /research && bash /research/mnistcode_final_verify.sh
cd /research && bash /research/kir_final_verify.sh
```

## Constraints and honest limitations

- Proof authority is the kernel/Lean boundary only; K-IR `:kirprove` abstains
  for all current records (`false_proof=0`, `proof_claims=0`).
- Web-derived evidence, facts, definitions, schemas, and code programs are
  defeasible data, not axioms.
- v0.0911 retrieval is extractive and mixed/limited; it does not synthesize
  novel code and depends on external pack/frozen weights.
- The dialogue screenshot uses an external experiment module compiled from a
  controlled synthetic micro-English textbook; it demonstrates native DLM
  REPL grammar/semantics/memory execution, not general English fluency or
  human-level naturalness.
- No raw model weights, checkpoints, or S1 weight modules are stored in the
  clean DLM tree. All runtime work is CPU-only native Maru Lisp; host Python
  is used only for generation/oracle/verification in experiment trees.
- Earlier release notes under `docs/release-08xx.md` remain historical.

## Documentation note

This README was refreshed for v0.0911 to document the current release, the
latest LLM <-> DLM REPL dialogue image, and the retained v0.0909-v0.0910
modules. Runtime source and data files remain unchanged; the added image and
transcript are documentation-only assets.
