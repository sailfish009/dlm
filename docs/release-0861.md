# DLM v0.0861 — symbolic answer routing ON/OFF ablation for dialogue/Turing probes

Base `dlm_v0.0860` ledger/grammar profile untouched; reference trees untouched; deterministic arm uses **no S1/model** (`s1_used=false`, `model_loaded=false`); external Superintelligence-1 weights absent; no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/symbolic_code.l` reused.

## Routing design

Host symbolic router `tools/run_symbolic_routing_0861.py`:
- **OFF**: existing DLM `:gtalk` grammar replies.
- **ON**: attempt DLM symbolic route first:
  1. `:symcode <utterance>` → symbolic Horn code;
  2. `:sctypecheck` type/arity gate;
  3. Horn closure/ambiguity stance;
  4. deterministic natural-language realization (`Yes — that follows from your premises.`, `No — that does not follow from your premises.`, clarification question for unresolved pronoun);
  5. literal arithmetic+color utterance → concise direct response;
  6. unsupported utterance (`ABSTAIN`) → fallback to existing `:gtalk` exactly in a fresh runtime.

## Deterministic results

| metric | OFF | ON |
|---|---:|---:|
| logic probes correct (6) | **0/6** | **6/6** |
| symbolic route used | 0 | **6** |
| literal `51` + banana yellow, no kitchen pollution | true | **true** |
| unsupported fallback used / identical to OFF | n/a | **true / true** |

- Gate `G-DLM-SYMBOLIC-ROUTING-0861`: **13/13 PASS**; suite `V0861-AGENT-ALL-PASS`.
- Ledger: data/dialogue_timeseries_0861.jsonl = v0860 142-record prefix + routing_off + routing_on + fallback_probe + summary = **146 records**.
- Ledger SHA-256: `c7e728f2b6f7807f53ccf7ef97bf8b1e5487fd3e4c63f5d2ceb5e2717ba761e2`
- Deterministic manifest: `a90a885f778e0358fb4daa14032af93c570c8383cdce973039f47bb03744ef40`

## Fresh qwen4-max Turing ON/OFF — both negative

`tools/run_turing_routing_0861.py` ran fresh 1-minute/8-turn Turing loops for both modes (same judge system prompt; generated questions differ per run):

- OFF: **machine**, confidence 96, human_likeness 2, coherence 3, 7 turns.
- ON: **machine**, confidence 94, human_likeness 2, coherence 2, 6 turns.
- Fresh transcripts: `out/turing_routing_0861.txt`, `out/turing_routing_0861.json`; fresh manifest `out/turing_routing_0861_manifest.json`.
- Interpretation: symbolic routing fixes **covered logic/direct-answer probes** (0/6→6/6) while unsupported conversational turns fall back to existing grammar; open-domain Turing human-likeness remains negative because most judge turns are social/personal and still use fallback chat responses.

## Honest limits

- Logic probes are the same controlled 6-item family used in v0853–0860; symbolic coverage is bounded grammar/type/arity, not open-domain NLU/full FOL.
- Realization templates are deterministic and terse; this improves directness but can read formulaic in open conversation.
- Fresh ON/OFF judge runs are not a controlled same-question comparison (question paths differ); deterministic battery is the controlled condition comparison.
- S1/model not used in deterministic routing; fresh Turing judge uses external qwen4-max API.
