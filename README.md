# dlm v0836

Local CPU-only DLM stack: deductive proof/arithmetic kernel, grammar-profile
dialogue REPL, VeIR arithmetic/language bridge, CPU-only code-agent pilot,
external Superintelligence-1 download/integration code, and a three-way
human + DLM + Superintelligence-1 REPL. Core 10 files / 2500 lines and
grammar profile 15 files remain unchanged from v0.0834; runtime:
`maru_v0.0034`. No model weights are stored in the DLM source tree.

## Three-way REPL: human + Superintelligence-1 + DLM

```bash
cd /research/dlm_v0.0836
python3 tools/run_threeway_repl.py
```

- Default `@all`: human message is sent to DLM REPL `:gtalk` and
  Superintelligence-1; both replies are appended to the shared transcript.
- `@dlm <msg>` routes only to DLM; `@llm <msg>` routes only to
  Superintelligence-1; `@remember <fact>` injects a fact into DLM event
  memory; `quit` persists and exits.
- Shared transcript: `out/threeway_dialogue.txt` and
  `out/threeway_dialogue.json`, updated after every turn.
- Model weights are external (`/research/models/Superintelligence-1`);
  downloader: `tools/download_superintelligence1.py`.
- Gate `G-DLM-THREEWAY-0836`: **8/8 PASS**; full `./verify.sh` passes.

## Superintelligence-1 dialogue demo

![DLM REPL conversation with Superintelligence-1](assets/superintelligence1_dialogue_0835.png)

Superintelligence-1 (local CPU float32, external weights) and DLM REPL
`:gtalk` alternate natural-language messages. Transcript is produced by
`tools/run_superintelligence1_dialogue.py` and rendered by
`tools/render_superintelligence1_dialogue_png.py`.

- PNG: `assets/superintelligence1_dialogue_0835.png` (1780x608)
- Transcript: `assets/superintelligence1_dialogue_0835_transcript.txt`
- Run: `python3 tools/run_superintelligence1_dialogue.py --turns 4`
- Observed: 4 turns, CPU-only (`gpu_used=false`), ~26 s; the 72.9M model is
  conversational but has limited instruction-following.

## Interactive DLM REPL (run and talk directly)

```bash
cd /research/dlm_v0.0836
./repl.sh
```

Loads `maru_v0.0034`, grammar profile, verified arithmetic axioms, number
words, web cache, and starts the interactive command loop. Type
`:gtalk <natural language message>` to chat with DLM; useful commands:
`:pevent I ate leftover pizza this morning`,
`:gtalk what did I say I ate this morning?`, `:gtalk what is 17 + 24?`,
`:help`, `:quit`. Output lines are `@@CMD (...)@@` records. Runner:
`src/agent/repl_grammar_0835.l`.

## Setup / download (code only, weights external)

```bash
python3 tools/download_superintelligence1.py --dest /research/models/Superintelligence-1
python3 tools/download_superintelligence1.py --check
```

- Default external path: `/research/models/Superintelligence-1` (not in this tree).
- Downloader manifest: `out/download_superintelligence1_manifest.json`.
- Required files: config, tokenizer, custom modeling code, `model.safetensors`.

## Deductive structure discovery assist (v0.0835)

`tools/run_superintelligence1_deduction_assist.py`:
- 12 Horn rule-structure discovery tasks; 4 candidate rule sets per task;
  exactly one satisfies public facts under an independent Datalog kernel.
- Superintelligence-1 computes candidate token log-likelihoods on CPU; DLM
  kernel checks candidates in LM-prior order and accepts the first sound rule.

Results:
- Accepted sound structures: **12/12** (unsound accepted 0).
- Mean kernel checks: **LM prior 1.333** vs random **2.500** vs fixed **2.417**.
- Top-1 candidate accuracy: **0.75** vs random **0.25**.
- CPU-only (`gpu_used=false`); no weights in DLM tree.
- Gate `G-DLM-SUPERINTELLIGENCE1-DEDUCE-0835`: **9/9 PASS**.

## Code-agent pilot (v0.0834, retained)

- `tools/run_code_agent_0834.py`: 12 VeIR op/const/simplify repair tasks with
  public/hidden tests and VeIR certificates; public 12/12, hidden 12/12.
- LLM judge `qwen4-max` average **8.79**, 12 valid items; CPU-only.
- Gate `G-DLM-CODE-AGENT-0834` **7/7 PASS** + `G-DLM-REPL-DEMO-0834` PASS.

## Gates / artifacts

- Latest gate `G-DLM-THREEWAY-0836`: **8/8 PASS**; `./verify.sh` runs
  downloader check, no-weights-in-tree check, three-way smoke test
  (`G-DLM-THREEWAY-0836`), and produces `V0836-AGENT-ALL-PASS`.
- Manifest: `out/threeway_0836_manifest.json`.
- Details: `docs/release-0836.md`; earlier: `docs/release-0835.md`,
  `docs/release-0834.md`.
