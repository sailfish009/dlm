# DLM v0.0838 — Superintelligence-1 ↔ DLM conversational deductive structure learning

Base `dlm_v0.0837` untouched; core 10 files / 2500 lines and grammar profile 15 files unchanged; optional guide profile adds `src/dlm/experiment_guide.l`; external Superintelligence-1 weights only; no `.safetensors` in DLM tree.

## Experiment

`tools/run_s1_dlm_structure_learning.py` runs a 12-task Horn rule-structure discovery dialogue:

1. DLM guide (`:egtask`) presents a task and its facts/positives/negatives.
2. Superintelligence-1 (external CPU float32, 72.9M) chooses a candidate rule set by token log-likelihood, using option scoring.
3. DLM's independent Datalog/Horn kernel checks the candidate against all positives and negatives.
4. On failure DLM returns a concrete counterexample (`:egfeedback`: missing positive or forbidden negative fact), and Superintelligence-1 re-chooses among remaining candidates.
5. On success DLM stores the verified structure ID in its shared library (`:egstore` / `:eglibrary`), and the dialogue continues with the verified library context.

## Observed results

- Final kernel-verified structures: **12/12 sound**, unsound accepted **0**.
- First-attempt S1 correct: **10/12** (single-shot discovery 83.3%).
- DLM counterexample feedback recovered both initial errors: `grandchild_reverse` at attempt 2 (after `missing_grandchild_c_a`), `child_relation` at attempt 3 (after two counterexamples).
- Mean kernel checks per task: **1.250** (15 total attempts across 12 tasks) vs random baseline **2.500**.
- Shared verified library grew to **12** entries.
- CPU-only (`gpu_used=false`); no weights in source tree.
- Gate `G-DLM-S1-DLM-LEARNING-0838`: **11/11 PASS**.
- Manifest: `out/s1_dlm_structure_learning_0838_manifest.json`; manifest SHA-256 `6e93ffdd7a698743d0fc4b550df292c8681221bd34e5afba0e857240b225e553`.
- Transcript: `out/s1_dlm_structure_learning_0838_transcript.txt` (root copy `/research/dlm_s1_dlm_learning_0838_transcript.txt`).

## Honest limits

- This demonstrates a bounded conversational repair loop over a fixed 12-task candidate set, with DLM's kernel as the truth authority and S1 as a probabilistic proposal prior. It does not show weight-level learning or open-ended reasoning.
- Superintelligence-1's first attempt was wrong on 2/12 tasks; DLM feedback supplies the counterexample and constraint that drives recovery.
- The shared library tracks verified task-structure IDs in the Lisp guide; full rule texts are stored in the transcript JSON. Cross-task transfer from the library was not isolated in this version.
- `TASK_DROP` lines printed during task construction are the intended filtering of malformed candidate tasks from the shared `mk_tasks()` generator; final suite count is 12.
