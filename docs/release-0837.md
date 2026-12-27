# DLM v0.0837 — DLM-guided experiment loop with Superintelligence-1 proposer

Base `dlm_v0.0836`; reference untouched; core 10 files/2500 lines and grammar profile 15 files unchanged (optional guide profile adds `src/dlm/experiment_guide.l`); external Superintelligence-1 weights only; no `.safetensors` in DLM tree.

## DLM guide + Superintelligence-1 loop

`src/dlm/experiment_guide.l` (optional `channel_guide.lst`) defines DLM guide commands:

- `:egguide <state> <round>` — next guide instruction and allowed action set;
- `:egcheck <state> <action>` — validate proposal (`ok`/`reject`) against state schema;
- `:egreport <round> <result>` — approve only when result is `sound=12/12`.

`tools/run_dlm_guided_experiment_loop.py` runs 2 guided rounds:

1. DLM guide asks Superintelligence-1 to propose next action (`copy`/`abort`).
2. Superintelligence-1 (external CPU float32 model) chooses via option token log-likelihood; in both rounds its first weak proposal was `abort`.
3. DLM guide rejects/redirects (`abort is not appropriate before any experiment round`) and asks for `copy`; Superintelligence-1 then proposes `copy`.
4. Orchestrator copies the previous version into isolated staging (`out/dlm_guided_versions/dlm_v0.0837_roundN`), bumps `VERSION` (`dlm_v0.0837+guide.rN`) and writes guided prereg metadata; base tree hash unchanged.
5. DLM guide asks for variant (`experiment_lm_prior`/`experiment_random`/`experiment_fixed`); Superintelligence-1 proposes `experiment_random` in both rounds.
6. DLM kernel runs 12 Horn rule-structure discovery tasks; accepted structures sound **12/12** in both rounds (`mean_checks=2.583`, top1=0.167).
7. DLM guide validates `report` and approves `sound=12/12`; loop persists transcript.

## Gate `G-DLM-GUIDED-LOOP-0837`: 10/10 PASS

`./verify.sh` checks downloader, no weights in tree, base untouched, 2 staged versions with bumped VERSION, both rounds sound 12/12 and approved, DLM guide checks in transcript, weak-proposal correction event, CPU-only flag, manifest hashes. Manifest `25604af0ac09dbe5c68f95da99b70d4c27f04d227cd04953dac7737afc1db3ed`; suite `V0837-AGENT-ALL-PASS`; transcript `out/guided_loop_0837_transcript.txt`.

## Limits

- Superintelligence-1 is weak: it selected abort initially and chose random variant; DLM guide supplies the corrective structure. This pilot demonstrates DLM-guided bounded loop, not autonomous model-led science.
- Experiment domain is the 12-task Horn rule-selection suite; variant `experiment_random` does not improve over LM-prior metrics; all accepted structures remain kernel-verified sound.
- Version copies are isolated under `out/dlm_guided_versions/` for provenance; no new top-level version directories are promoted automatically.
