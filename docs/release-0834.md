# DLM v0.0834 — CPU-only code-agent pilot over Maru VeIR kernel

Base `dlm_v0.0833`; reference untouched; core 10 files/2500 lines and grammar profile 15 files unchanged. Runtime `maru_v0.0034`.

## Code-agent harness

`tools/run_code_agent_0834.py` implements a CPU-only workspace tool loop:
`read_file -> run_public_tests -> propose_and_test candidates -> apply_patch -> verify/run -> hidden-test evaluation -> LLM judge`.

- 12 self-contained VeIR IR repair/simplify tasks generated deterministically in `agent_workspace/`:
  - 4 op-repair tasks (wrong `arith.addi/subi/muli`; public tests identify unique correct op; hidden tests held out);
  - 4 const-repair tasks (wrong i32 constant; search 0..6 against public tests; hidden held out);
  - 4 simplify tasks (`add-zero`, `mul-one`, `sub-self` redundant identity; agent runs Maru VeIR meta rewrite/fold with certificate; semantics preserved).
- All candidates are parsed/verified/executed only by `maru_v0.0034` VeIR (`vm-parse-file`, `veir-verify`, `veir-run`, `vm-cert-rewrite-fold`, `veir-print-file`); no GPU/torch/CUDA.
- Tool trace records candidate counts, patch path, before/after test values; artifact and task manifest hashes recorded.
- LLM judge `qwen4-max` scores final patches and traces for correctness/minimality/verifiability.

## Gate `G-DLM-CODE-AGENT-0834`: 7/7 PASS

Command `./verify.sh` (~36 s). Manifest `0d1c4701dfef298e9730ea62e55a8f682d675c793d69febd9f7eebba6d45977c`; suite `V0834-AGENT-ALL-PASS`.

- CPU-only check true (no CUDA env/torch loaded).
- Public tests **12/12**, hidden tests **12/12**, VeIR verify **12/12**; simplify tasks reduced/replaced redundant identities with rewrite certificates.
- LLM judge returned valid **12-item** JSON with **average score 8.79** and passed=true.
- Deterministic task manifest and artifact hashes pass.

## Interpretation/limits

This is a narrow VeIR IR repair pilot: candidate generation is bounded local edit search (single constant/op replacement + certified rewrite), task size is small, and the agent does not yet edit arbitrary Python/JavaScript files or use a general code-generation model. It demonstrates the required GPU-free tool loop (read/test/propose/patch/verify/hidden-test/judge) over DLM's Maru VeIR kernel. Next step is expanding to mixed Maru Lisp/Python workspace tasks and integrating Superintelligence-1 as a comparison baseline where local weights allow.


## Natural-language DLM REPL demo

`tools/run_dlm_repl_nl_demo_0834.py` renders an actual natural-language
REPL session (`human/llm>` instruction → `DLM>` response/action report):
actual Maru DLM `:gtalk` turns (breakfast, `17+24` via VeIR arithmetic,
event-memory recall) plus actual v0834 code-agent repair of
`agent_workspace/op0.mlir` (`arith.subi → arith.addi`, public/hidden 2/2,
VeIR verify ok). Screenshot: `assets/dlm_repl_nl_0834.png`; transcript:
`assets/dlm_repl_nl_0834_transcript.txt`; gate `G-DLM-REPL-DEMO-0834` PASS
(included in `verify.sh`).
