# DLM v0.0835 — Superintelligence-1 downloader + deductive structure discovery assist

Base `dlm_v0.0834`; reference untouched. Core 10 files / 2500 lines and grammar profile 15 files unchanged; no model weights are stored in the DLM tree.

## External model download code only

`tools/download_superintelligence1.py` downloads `plasmova/Superintelligence-1`
to an external directory (`/research/models/Superintelligence-1` by default)
using `huggingface_hub.snapshot_download`, verifies required files, hashes the
weights, and writes `out/download_superintelligence1_manifest.json`. `--check`
validates an existing download offline. The script fails if any `.safetensors`
file appears inside the DLM source tree.

## Superintelligence-1 assists DLM deductive structure discovery

`tools/run_superintelligence1_deduction_assist.py` implements a 12-task Horn
rule-structure discovery experiment:

- Each task supplies positive/negative target facts and 4 candidate rule sets
  (exactly one semantically correct under an independent Datalog closure
  kernel). The correct option position is shuffled deterministically.
- Superintelligence-1 (local CPU float32, external model directory) computes
  average token log-likelihood for each candidate rule text.
- DLM kernel tests candidates in LM-score order and accepts the first rule
  satisfying all public facts; a separate oracle check confirms soundness.
- Baselines: deterministic random permutation order (all 24 permutations
  averaged) and fixed display order.

Observed:
- Tasks: **12**; accepted sound structures **12/12** (unsound accepted = 0).
- Mean kernel checks to discovery: **LM prior 1.333** vs random **2.500**
  (saving **1.167** checks) vs fixed order **2.417**.
- Model top-1 accuracy **0.75** vs random **0.25**.
- Model was run on CPU (`gpu_used=false`); weights remain outside the DLM tree;
  deterministic score replay and manifest hashes pass.

## Gate `G-DLM-SUPERINTELLIGENCE1-DEDUCE-0835`: 9/9 PASS

`./verify.sh` (~10 s) checks downloader `--check`, no weights in DLM tree,
tasks 12, kernel acceptance/soundness 12/12, LM check saving over random and
fixed order, top1 > random, deterministic scores, and manifest hashes.
Manifest `46b1eb616582441ee4b8e53bc857ec2ddb7b90e699e0813b55d8e31756bd6783`; suite `V0835-AGENT-ALL-PASS`.

## Limits

- Structure discovery is a small 12-task Horn rule-selection benchmark; the
  model acts as a language prior over candidate structures, not an autonomous
  theorem prover.
- Superintelligence-1 (72.9M) is weak at open-ended instruction following; its
  value here is ranking well-formed candidate rules; kernel verification keeps
  accepted structures sound.
- Model weights are downloaded by users from Hugging Face; they are not part
  of the DLM source archive.


## Superintelligence-1 dialogue demo (PNG)

`tools/run_superintelligence1_dialogue.py` alternates 4 natural-language turns
between local CPU Superintelligence-1 and DLM REPL `:gtalk`; transcript is
rendered by `tools/render_superintelligence1_dialogue_png.py` to
`assets/superintelligence1_dialogue_0835.png` (replaces the previous DLM REPL
demo image in the README). Observed CPU-only transcript: greeting exchange,
DLM day response, model template/repetition errors on the last turn; this is
recorded honestly as a small-model dialogue baseline.
