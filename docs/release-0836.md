# DLM v0.0836 — human + Superintelligence-1 + DLM three-way REPL bridge

Base `dlm_v0.0835`; reference untouched; core 10 files/2500 lines and grammar profile 15 files unchanged; external model weights remain outside the DLM tree.

## Three-way bridge

`tools/run_threeway_repl.py` starts the real DLM grammar REPL (`:gtalk`) and loads external `plasmova/Superintelligence-1` on CPU float32. It adds a three-party loop:

- default `@all`: human message -> DLM reply -> Superintelligence-1 reply using the shared transcript context;
- `@dlm <msg>`: route only to DLM;
- `@llm <msg>`: route only to Superintelligence-1;
- `@remember <fact>`: inject a fact into DLM event memory (`:pevent`);
- `quit` / EOF: close and persist transcript.

Shared transcript is saved after every turn to `out/threeway_dialogue.txt` and `out/threeway_dialogue.json` (human, DLM, Superintelligence-1 history), with `gpu_used=false`. The LLM receives recent shared history; DLM receives each routed human prompt and its own event/slot memory. Full transcript injection into DLM's internal grammar memory requires `@remember`/`:pevent` or future grammar integration.

## Gate `G-DLM-THREEWAY-0836`: 8/8 PASS

`./verify.sh` checks downloader `--check`, no model weights in tree, scripted 3-turn smoke run (`hello`, `17+24`, breakfast), shared transcript and JSON speakers (human/DLM/Superintelligence-1), math answer 41, JSON validity, CPU flag, and manifest hashes. Manifest `914658abe684aabbb9f056e5c97d3a65c7d70984c52bce85b3783e755ff46d8d`; suite `V0836-AGENT-ALL-PASS`.

## Limitations

- 72.9M Superintelligence-1 has limited instruction-following and may produce template/repetition artifacts; shared context is host-managed, not a unified transformer memory for DLM.
- DLM grammar profile remains bounded/rule-based; no arbitrary open-domain dialogue or unified neural-symbolic context window.
