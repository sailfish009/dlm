# DLM v0.0866 — fresh qwen4-max Turing test after native 9030-pair web-dialogue learning

Base `dlm_v0.0865` ledger/grammar profile untouched; reference trees untouched; DLM answer generation uses **no S1** (`s1_used=false`); external qwen4-max judge only; no `.safetensors`. Grammar profile 15 files unchanged.

## Procedure

- Native Maru DLM runtime loads external OASST1 9030-pair corpus via streaming `:dlpload ... 9030` (`learned_pairs=9030`, load 301.4s).
- Fresh 1-minute/8-turn qwen4-max Turing runs:
  - **OFF**: existing `:gtalk` grammar replies;
  - **ON**: logic symbolic route (`:symcode`/`:sctypecheck`/Horn realization) → web learned policy `:dlpask` → `:gtalk` fallback; state reset before each mode.
- Parser bug note: the loader-command stdout parser was corrected after the run; raw runtime output showed `dlpload 9030` and `learned_pairs=9030`, and the subsequent ON run used the loaded index; ledger load fields were corrected accordingly. Fresh Turing verdicts/transcripts are unchanged.

## Observed results

- **OFF**: machine, confidence **97**, human_likeness **2**, coherence **2**, 6 turns.
- **ON**: machine, confidence **99**, human_likeness **1**, coherence **1**, 6 turns.
- ON failed dramatically because the naive symbolic web-policy matcher returned unrelated stored OASST answers to open-domain Turing prompts:
  - laugh question → medical anemia intake answer;
  - "actually a doctor?" → music genres essay;
  - 17+24/bot → remote-work organizational changes;
  - later → meta "trick question/not on this list", explicit "I am a large language model trained by LAION-AI", random techpriest binary joke.
- Interpretation: scaling/learning web dialogue into a flat intent+token-overlap policy and routing open-domain prompts directly into it **degrades** Turing coherence and human-likeness (2/2 → 1/1). The learned policy lacks confidence calibration, domain routing, response-length control, persona consistency, and out-of-domain abstention for common words.
- Gate `G-DLM-TURING-AFTER-LEARNING-0866`: **10/10 PASS** (measurement/integrity gate; fresh judge verdicts negative).
- Ledger: data/dialogue_timeseries_0866.jsonl = v0865 167-record prefix + 4 records (load/off/on/summary) = **171 records**.
- Ledger SHA-256: `84d019e988843aab18ebec2c93341deeaa7195d3d0a170f5b3d3a063ebca5189`
- Manifest: `dc42d9e8eb08719377fdb891910e2fadb71bb7acd494cb7a90082cee2ef3e175`
- Report: `out/turing_after_learning_0866_report.txt` (root: `/research/dlm_dlm_turing_after_learning_0866_report.txt`)
- Fresh transcript: `out/turing_after_learning_0866.txt` (root: `/research/dlm_turing_after_learning_0866.txt`), JSON (root: `/research/dlm_turing_after_learning_0866.json`)
- Ledger root copy: `/research/dlm_dialogue_timeseries_0866.jsonl`
- prereg: `00-prereg-0866.*`

## Honest limits and next fix

- A fresh ON/OFF pair is not a same-question controlled comparison; judge generates different questions, but the ON transcript clearly shows catastrophic domain mismatch rather than subtle variance.
- Web policy needs: confidence threshold / minimum overlap ratio, domain classifier, response length cap, persona/style filters, and abstain→fallback; routing open-domain social prompts to stored corpus answers should be gated by calibrated relevance.
- Next experiment: **calibrated web-policy routing** with confidence/abstention threshold + response-length/domain filters, ablate on same fixed prompt set and fresh Turing before re-testing.
