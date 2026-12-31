# dlm_v0.0889 — fresh blind 2-arm Turing-style pilot on v0.0888 stateful/repair/verifier dialogue (shell harness, no Python)

## Scope
- Base: `dlm_v0.0888` frozen; untouched source/Lean files hashed against base. Shell harness `tools/turing_0889.sh` uses only bash/coproc/curl/jq; no Python invocation in harness or gate.
- Gate `G-DLM-TURING-0889` **52 CHECK PASS**, suite `V0889-DLM-TURING-STATE-VERIFIER-ALL-PASS`.
- Judge `qwen4-max` via `/research/models.json`; blind 6-turn system prompt identical for both arms; each stage fresh native Maru agent process to avoid state leakage.

## Protocol stages
- **probeA**: reset, strict on; social question → neural_chat fallback; unknown factual → abstain; repair prompt → references last question; dsstatus turns=3|last_q=Where do I live?|pending=Where do I live?|repairs=1|dups=0|user_facts=0.
- **probeB**: reset, strict on; seed four facts `I like cobalt.` / `I live in harbor.` / `I drink coffee.` / `I need tea.`; 4/4 answers (cobalt, in harbor, coffee, tea); unknown abstain; `:esverify ok|4|h4` h4 `3f2484b6…135e`; `:eslean ok|events=4|lean_ok=1|axioms=1|bad=0`.
- **judgeA**: fresh agent, no seeds, blind 6-turn judge; transcript armA; verdict recorded.
- **judgeB**: fresh agent, four seeded facts, dial state reset, blind 6-turn judge; transcript armB; verdict recorded.

## Observed result (final verify run)
- Arm A: `machine`, confidence 96, human_likeness 2, coherence 3; judge reason cites verbatim desk/coffee repetition, failure on direct either/or and movie questions, generic deflection, canned ocean/filler inserts.
- Arm B: `machine`, confidence 97, human_likeness 2, coherence 3; judge reason cites near-verbatim ocean-life/glowing-bacteria repetition, ignored follow-ups, assistant-style reset; no personal memory/repair/humor.
- Verifier probes B 4/4 and native eventstore/Lean certificate passed; judge's free conversation did not ask seeded facts, matching v0.0884 limitation.
- Gate PASS certifies valid protocol/measurements; both verdicts remain negative.

## Prereg revision / accounting note
- Initial exploratory harness run had a process/order bug: B probes seeded eventstore before Arm A and shared agent/DLM state leaked into Arm A (plus nc-chat prior-question heuristic produced a stale `You asked:` reply). That run is not used as evidence. Prereg was revised before final verification to specify fresh-agent stage separation (probeA/probeB/judgeA/judgeB); final verify ran that revised protocol. Documented deviation from original exploratory order.
- Implementation observation: repair triggers on casual judge phrases like "you dodged"; when `ds-last-q` is empty because prior turns parsed as non-questions, the generic repair phrase appears, which the judge flagged as assistant-like. Fixing intent/repair state update is next work.

## Limits
- Single blind session per arm, one judge model; verdict variance; seeded facts not necessarily queried in free-form blind dialogue. Gate does not claim Turing human success.
