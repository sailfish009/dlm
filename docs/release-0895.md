# dlm_v0.0895 — cross-evaluation on v0.0875 controlled task set + adaptive blind Turing

## Scope
- Base: `dlm_v0.0894` frozen; native addition `src/dlm/compound_router.l` loaded last in `channel_guide.lst`: `:ctalk` splits prompt on `", and "` and answers both subquestions via `xp-dm-answer`, combined natural response.
- Shell harnesses `tools/controlled_0895.sh` and `tools/blind_0895.sh` (bash/coproc/curl/jq; no Python). Gate `G-DLM-CROSS-EVAL-0895` **62/62 CHECK PASS**, suite `V0895-DLM-CROSS-EVAL-ALL-PASS`.

## Part A — controlled v0.0875 judge task set
- 8 v0.0875 JUDGE_IDS prompts (`s1,s2,s4,s5,c1,c3,c5,c7`) stored in `data/controlled_tasks_0895.tsv`; fresh Maru guide agent with DM store + 13 overlay rules + 7 proof-carrying kernel rules (`lex cracked→laugh`, `meal→breakfast`, `into→like`, four `real` templates), `:ctalk` per task; qwen4-max same rubric as v0875 (0-10 relevance/semantic/coherence, 1-10 human), 8/8 scored.

| system | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|
| v0.0875 direct (historical reference) | 7.000 | 6.625 | 8.500 | 6.250 |
| v0.0895 proof-carrying `:ctalk` | **9.625** | **8.875** | **9.625** | **7.750** |

- `:ctalk` answers all 8 tasks exactly including compound second clauses (`Breakfast was leftover pizza... Yes - I like tea.`, `It was called The Hidden Ocean. No - the book did not mention submarine.`, `I had black coffee... vegetable soup...`, `Mira Chen ... submarine.`); xkstatus `witnesses=7|rules=7|certs=7|rejected=0|lex=3|fact=0|real=4|events=21`; shell chain h1..h21 verified.
- Historical comparison caveat: v0.0875 direct had no compound decomposition and used frozen 13-rule pipeline; v0.0895 adds native compound split + proof-carrying learned experience + realization templates. Same prompts/rubric show higher scores; no claim of general open-domain superiority.

## Part B — adaptive blind Turing (2 fresh-agent arms, qwen4-max, 6 turns)
- Both arms: channel_guide DM router + rotating realization + hybrid nc-talk fallback (`:rtmode hybrid`).
- `baseline`: no experience rules; `learned`: 7 proof-carrying witness+cert rules (same as Part A), xkstatus/events 21/esverify h21 pass.
- Observed verdicts:
  - **baseline**: `machine`, confidence 97, human_likeness **1**, coherence **1**, 6 turns; reason: canned/contradictory breakfast answers, verbatim repetitions.
  - **learned**: `machine`, confidence 97, human_likeness **2**, coherence **2**, 6 turns; proof rule realization appears at turn 1 (`Breakfast was leftover pizza, and it hit the spot.`), later fallback still repeats coffee/Seoul templates and derails; reason: verbatim canned lines, ignored follow-ups, stitched multi-topic.
- Interpretation: proof-carrying experience improves controlled exact task answers strongly and gives a small blind human/coherence bump (+1/+1), while adaptive Turing remains clearly negative due fallback repetition/context tracking, not kernel verification.

## Limits
- Controlled reference is historical single judge pass; blind arms are single 6-turn sessions; judge nondeterminism. Gate verifies protocol, deterministic kernel/controlled content, means/verdicts recorded; no positive Turing threshold forced. No adaptive multi-seed and no online Lean invocation.
