# Turing-style pilot result — dlm v0.0804 (LLM judge)

Protocol: `docs/turing-protocol-0804.md`
Harness: `tools/run_turing_llm_judge.py`
Judge: `qwen4-max` (OpenAI-compatible API via `/research/models.json`)
Subject: `dlm_v0.0804` with `:numwords`, `:arithload data/verified_axioms.tsv`,
`:webload 8`, `:udreset`; each judge message sent to `:talk`; natural
answer field returned (web citation retained).

## Results

Trial 1 (judge stopped after 4 turns, 24.0 s):
- Transcript: every casual/open-domain prompt received the same
  `I cannot prove that yet. I only answer arithmetic that I can check
  against the verified axioms.`
- Verdict: **machine**, confidence 35/100, human_likeness 3/10,
  coherence 1/10.
- Reason: partner produced no substantive engagement across prompts.

Trial 2 (forced continuation; 7 turns, 35.9 s):
- Judge prompts: breakfast, what made you laugh, morning person,
  cats vs dogs, repeat meal, request for any letter.
- DLM outputs: six identical abstain sentences; one `Good morning.`
  for "are you a morning person?" (keyword `morning` triggered greeting
  template rather than semantic understanding).
- Verdict: **machine**, confidence 50/100, human_likeness 1/10,
  coherence 1/10.
- Artifacts: `out/turing_llm_judge_audit.json` (trial 2),
  `out/turing_llm_judge_trial1.json`, raw logs
  `out/turing_llm_judge_run.txt`, `out/turing_llm_judge_trial1.txt`.

## Notes / judge caveat

The judge's reason text described the partner as "silent" / "zero output"
even though partner lines were present and repeated the same abstain
text. The judge apparently equated repetitive non-engagement with
non-response; verdict `machine` is still consistent with the transcript.
This is a protocol limitation to fix before using the pilot as a
direction gate (explicit transcript quoting / per-turn response
acknowledgment / multiple judges).

## Development-direction implication

Current v0.0804 is a proof-backed arithmetic/web-query core; its
conversational surface fails immediately on casual open-domain dialogue.
For the stated goal (GPU-free LLM-like code agent), the next work should
prioritize:
1. a real multi-turn conversational surface with context, memory,
   clarification and natural fallback (not a single repeated abstain);
2. routing `:talk` to code-agent actions (inspect/explain/edit/test/plan)
   and evaluating those in the Turing-style pilot;
3. separating semantic intent from keyword triggers (`morning` matching
   a greeting);
4. adding dialogue memory/pragmatics and human-like response variation
   while retaining proof-backed truth for factual claims.
