# Turing test v0.0823

Protocol: 8-turn/1-minute LLM judge (`qwen4-max`, `qwen-custom`),
grammar profile (`:gtalk`, now 15 profile files incl `neurosym_chat.l`),
state manifest.

- Manifest: `7811da9f2d361bb1363c491c488193ab77e5d877f9ffb8d0d7e421634739c73b`
- Turns 8; elapsed 42.24 s; coverage loaded/available exact 0/8
- Verdict: **machine**, confidence **96**, human_likeness **2**,
  coherence **5** (previous v0822 coherence 3)
- Deterministic gate `G-DLM-NEURO-CHAT-0823`: 24/24 PASS
- Key transcript:
  - breakfast social reply, cold-pizza memory reference, coffee drip/home
    answer, weather Seoul/no-rain, and coffee annoyance answer all natural;
  - concrete specifics (beans, dark vs light roast, bag brand, local time,
    street food) fell to generic deflections and question-back endings;
  - no verbatim multi-turn repeats, no template leak; mixed-intent
    `17 times 3 + ocean book title` answered both parts in an earlier probe.
- Judge summary: fluent small talk but systematic avoidance of concrete
  verifiable details; machine verdict with improved coherence.
