# Turing-style pilot protocol (dlm v0.0804, LLM judge)

Goal: detect whether DLM development is moving toward a usable GPU-free
code-agent conversational core by measuring blind human/machine
distinguishability with an LLM judge.

Protocol (predefined before run):
- Subject: `dlm_v0.0806` loaded with the existing verified arithmetic
  axioms, number words, and 8 cached web dialogue pages; every judge
  message is sent to `:talk` and the natural-language answer field is
  returned (web answers keep their page/row/proof citation).
- Judge: independent OpenAI-compatible LLM call (`qwen4-max` by default)
  acting as a human Turing-test interrogator. It does not know the
  subject implementation.
- Budget: 1 minute / at most 8 judge turns (whichever comes first);
  judge may stop earlier and give verdict.
- Blind verdict: `human` or `machine`, confidence 0-100, plus 1-10
  human-likeness/coherence scores and reasons.
- This is a diagnostic pilot, not a claim of formal Turing-test validity.
  No human confederate or positive control is included.
