# DLM v0.0876 — recursive chain decomposition depth 2/3/4 + failure propagation + internal-vs-visible trace separation

Base `dlm_v0.0875`; ledger starts with v0875 231-record prefix; grammar profile 15 files unchanged; reference trees untouched; `dialogue_meaning.l`, `dm_store_0868.tsv`, `dialogue_induction.l`, `dialogue_realization.l` frozen; no S1/model answers; no `.safetensors`.

## What was tested

- Extended decomposition from fixed two-part `", and "` to global recursive split over all `", and "` delimiters (2/3/4 atomic subquestions), answering sequentially with shared symbolic context; added partial abstention propagation tasks where one subquestion is OOD/unsupported.
- 19 tasks:
  - single 6 (control)
  - chain depth2 4, depth3 4, depth4 3 (11 chain tasks; 5 context-dependent)
  - failure propagation 2 (covered + Jupiter/quantum-book OOD)
- Four arms, resetting full store/context per task:
  - `direct`: answer only
  - `visible_chain`: full step trace + conclusion
  - `internal_summary`: compute/verify internal chain steps, output only concise joined answer (no `Step` labels)
  - `internal_no_context`: same but reset context/store between subquestions (context ablation)
- Judge 8 representative tasks across `direct`, `visible_chain`, `internal_summary` with qwen4-max (relevance, semantic_fidelity, coherence, human_likeness 1-10).

## Observed results

| arm | total /19 | single /6 | depth2 /4 | depth3 /4 | depth4 /3 | failure /2 | context /5 | trace /19 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| direct | 6/19 | 6 | 0 | 0 | 0 | 0 | 0 | - |
| visible_chain | **19/19** | 6 | 4 | 4 | 3 | 2 | 5 | **19/19** |
| internal_summary | **19/19** | 6 | 4 | 4 | 3 | 2 | 5 | **19/19** |
| internal_no_context | 16/19 | 6 | 3 | 3 | 2 | 2 | **2/5** | 19/19 |

- `visible_chain` emits `Step 1:...` on 19/19 tasks; `internal_summary` hides Step labels on 19/19 while internally verifying trace 19/19.
- No-context ablation loses 3 context-dependent tasks (context 2/5; total 16/19), showing shared symbolic context is what carries book-pronoun/recall chains.
- Failure propagation: chain answers covered subquestion and preserves abstain phrasing on the OOD subquestion (2/2).

### Paired judge (8 tasks)

| arm | relevance | semantic_fidelity | coherence | human_likeness |
|---|---:|---:|---:|---:|
| direct | 5.125 | 2.375 | 6.875 | 4.875 |
| visible_chain | 7.250 | **4.000** | 6.375 | 1.625 |
| internal_summary | **8.375** | 3.500 | **7.500** | **5.125** |

Deltas:
- `internal_summary - direct`: relevance **+3.250**, semantic_fidelity **+1.125**, coherence **+0.625**, human_likeness **+0.250**
- `internal_summary - visible_chain`: relevance **+1.125**, semantic_fidelity -0.500, coherence **+1.125**, human_likeness **+3.500**
- `visible_chain - direct`: relevance +2.125, semantic_fidelity +1.625, coherence -0.500, human_likeness -3.250

Gate `G-DLM-CHAIN-DEPTH-0876`: **28/28 PASS**; ledger **239 records**; ledger SHA `36b3b7ca20378e7f4463b89a4fd1e780285de2c47f2f5de40f75b33a85c0fee7`; manifest `726856b9766c3baaf583a475eb484b32481f03cf5ed2b107cd4759de2cd8b5c4`.

## Interpretation

- Hidden internal chain with concise summary recovers human_likeness (+3.5 vs visible trace) while preserving deterministic accuracy (19/19), relevance, and coherence; visible full trace remains best only on judge semantic_fidelity by 0.5.
- Chain depth 2/3/4 is solved with verified sequential steps; shared context is essential for coreference/recall chains.
- Judge semantic_fidelity absolute values are low across arms on multi-part tasks because replies contain multiple answer clauses; deterministic required-term correctness and trace verification remain the primary outcome metrics.

## Honest scope and limits

- 19 small controlled tasks; decomposition is delimiter-based (`", and "`), not general multi-clause discourse parsing.
- Internal trace is still deterministic symbolic computation, not learned neural CoT.
- Judge has 8 tasks/arm, single pass, and task responses are not natural open-domain chit-chat; no adaptive Turing.
- Prereg deviation: none.

## Files

- `tools/run_chain_depth_0876.py`
- `out/chain_depth_0876_report.txt`, `out/chain_depth_0876.json`, `out/chain_depth_0876_manifest.json`, `out/chain_depth_0876_audit.json`
- prereg: `00-prereg-0876.sh/.out/.sha256`
- root copies: `/research/dlm_chain_depth_0876_report.txt`, `/research/dlm_chain_depth_0876.json`, `/research/dlm_dialogue_timeseries_0876.jsonl`

## Reproduce

```bash
cd /research/dlm_v0.0876
./verify.sh
# G-DLM-CHAIN-DEPTH-0876 PASS
# V0876-AGENT-ALL-PASS
```
