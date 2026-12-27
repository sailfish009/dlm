# DLM v0.0841 — Superintelligence-1 as post-hoc Turing-test review/repair assistant

Base `dlm_v0.0840` untouched; reference trees untouched; core 10 files / 2500 lines and grammar profile 15 files unchanged; optional guide profile adds `src/dlm/experiment_guide.l`; external CPU float32 Superintelligence-1 weights only; no `.safetensors` in DLM tree. Runtime `maru_v0.0034`.

## Role and protocol

Superintelligence-1 is used **outside the blind Turing test** as a post-hoc reviewer, not as the judge and not as a generator of tested DLM answers. The source evidence is a snapshot of the latest fresh Turing run (`dlm_v0.0833`: 7 turns, qwen4-max judge verdict **machine**, confidence 88, human_likeness 3, coherence 4) at `data/turing_review_0833.json`.

`src/dlm/experiment_guide.l` adds DLM review commands:
- `:trvote <turn> <issue> <answer>` — validate targeted defect check; reject wrong answer with guidance;
- `:trfix <issue> <fix>` — validate allowed repair action;
- `:trreport` — count accepted review votes and repair actions.

`tools/run_s1_turing_review_0841.py`:
1. Presents 4 judge-cited defects to S1 as targeted yes/no checks with transcript context:
   - turn 4 `repeat` (repeated mug description after topic moved on);
   - turn 5 `generic` (generic aphorism instead of personal specific);
   - turn 6 `recycled` (reused cold-coffee complaint);
   - turn 7 `non_sequitur` (non-answer to microwave question).
2. DLM guide validates S1's answer; on rejection provides judge-rationale cue and lets S1 retry.
3. After each confirmed defect, S1 chooses among 4 allowed repair actions; DLM guide validates and narrows remaining choices on rejection; saves a repair plan (not applied to DLM in this version).

## Observed results

- S1 review first-attempt correct: **3/4** (turns 4, 5, 6 correct; turn 7 initially wrong, recovered on attempt 2 after DLM cue).
- Review final accepted by DLM guide: **4/4**; total review attempts **5**.
- S1 repair selection first-attempt correct: **1/4** (generic repair correct; other 3 corrected after DLM guide rejection/feedback); final allowed repair actions **4/4**; total repair attempts **7**.
- Repair plan: `repeat -> add_topic_shift_repeat_guard`, `generic -> add_specific_answer_template`, `recycled -> add_prior_detail_dedup`, `non_sequitur -> add_direct_answer_first`.
- Judge verdict preserved: **machine / confidence 88 / human_likeness 3 / coherence 4**.
- CPU-only (`gpu_used=false`); no weights in tree; base v0.0840 hash unchanged.
- Gate `G-DLM-S1-TURING-REVIEW-0841`: **11/11 PASS**; suite `V0841-AGENT-ALL-PASS`.
- Manifest SHA-256: see `out/turing_review_0841_manifest.json`.

## Honest limits

- S1 is not a reliable blind Turing judge (72.9M, weak instruction following). The gate measures a **scaffolded post-hoc review/planning loop**, not S1's independent judgment.
- S1's first-attempt repair choice was only 1/4; DLM guide supplied the allowed repair name after rejection, so final 4/4 mostly shows DLM guide validation, not strong S1 planning.
- The repair plan was **not applied** and no fresh Turing re-test was run in v0.0841. The judge verdict remains the failed machine verdict from v0.0833.
- Using S1 to filter or generate DLM's live answers would invalidate a standalone DLM Turing test; keep S1 post-hoc or report any mixed system explicitly.
