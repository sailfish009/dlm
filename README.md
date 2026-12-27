# dlm v0834

CPU-only code-agent pilot over the Maru VeIR kernel, plus a natural-language
DLM REPL demonstration screen. Core 10 files / 2500 lines and grammar
profile 15 files remain unchanged; runtime: `maru_v0.0034`.

## Natural-language DLM REPL demo

![DLM REPL natural-language session](assets/dlm_repl_nl_0834.png)

A human or LLM enters natural-language questions or instructions. DLM
responds directly, and for code-repair requests it runs the workspace tool
loop (`read_file -> run_public_tests -> propose_and_test -> apply_patch ->
veir-verify -> veir-run`) and reports the verified result.

- Screenshot PNG: `assets/dlm_repl_nl_0834.png` (1750x994)
- Transcript: `assets/dlm_repl_nl_0834_transcript.txt`
- Reproduce: `python3 tools/run_dlm_repl_nl_demo_0834.py`
- Gate: `G-DLM-REPL-DEMO-0834` PASS (included in `./verify.sh`)

Example session:
- `what did you have for breakfast today?` -> DLM dialogue answer
- `what is 17 + 24?` -> `24 plus 17 is 41` (VeIR arithmetic fallback)
- `what did I say I ate this morning?` -> `leftover pizza` (event memory proof)
- `please repair agent_workspace/op0.mlir ...` -> `arith.subi -> arith.addi` patch, public 2/2, hidden 2/2, VeIR verify ok, final report

## Code-agent pilot

- 12 self-contained VeIR op/const/simplify repair tasks with hidden tests:
  public 12/12, hidden 12/12, VeIR verify 12/12; rewrite certificates for
  simplify tasks.
- LLM judge `qwen4-max` average **8.79**, 12 valid items; CPU-only (no
  GPU/CUDA/torch).
- Gates: `G-DLM-CODE-AGENT-0834` **7/7 PASS**,
  `G-DLM-REPL-DEMO-0834` **PASS**; suite `V0834-AGENT-ALL-PASS`.
- Manifest: `0d1c4701dfef298e9730ea62e55a8f682d675c793d69febd9f7eebba6d45977c`.
- Details: `docs/release-0834.md`.
