# DLM v0.0859 — symbolicization ablation: NL-only vs NL→symbolic vs symbolic+kernel feedback

Base `dlm_v0.0858` ledger/grammar profile untouched; reference trees untouched; **no S1/model** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/symbolic_code.l` reused.

## Conditions

Same six controlled dialogue logic problems:
1. **NL-only baseline**: DLM `:gremember`/`:gquery` raw grammar event-memory QA.
2. **NL→symbolic**: DLM `:symcode` generates Horn symbolic code; host/DLM kernel closure computes stance/answer (`yes`/`no`/`clarify`); transfer-before on unseen `has`/`possesses`/`all_plural` + unsupported; retraction tests (remove `cat(milo)` fact; remove recursive ancestor rule).
3. **Symbolic + kernel/self-expansion feedback**: abstain log → `:scpropose` → `:scapply/:scaccept` verified expansions (target exact + base6 regression + prior targets) → transfer-after; retraction; unsupported abstention.

## Observed results

| metric | NL-only | NL→symbolic | symbolic+kernel feedback |
|---|---:|---:|---:|
| base answer accuracy | **1/6** | **6/6** | **6/6** |
| unseen transfer resolved | n/a | 0/3 (3 abstain) | **3/3** (unsupported stays abstain) |
| retraction effect | n/a | **2/2** | **2/2** |
| unsupported sentence | n/a | abstain | abstain (`unsupported_pattern`) |
| S1 / model used | false | false | false |

- NL-only baseline answered only 1/6 (universal rules, pronoun ambiguity, time binding, recursive closure break event QA); symbolicization reaches 6/6 via Horn closure/ambiguity.
- NL→symbolic before feedback abstains on all 3 unseen patterns; after DLM self-expansion proposals accept `has_rule`, `lex_possesses`, `all_plural`, transfer resolves 3/3 while base6 regression stays 6/6.
- Retraction: removing `cat(milo)` flips cats query `entailed→not_entailed`; removing recursive ancestor rule flips `ancestor(a,c) entailed→not_entailed` (2/2 in both symbolic modes).
- Unsupported sentence remains `ABSTAIN|unsupported_pattern`.
- Ledger: data/dialogue_timeseries_0859.jsonl = v0858 123-record prefix + 8 condition records + summary = **132 records**.

## Gate `G-DLM-SYMBOLIC-ABLATION-0859`: 14/14 PASS

Checks ledger prefix v0858, seq strict, required records, symbolic base 6/6, symbolic > NL-only, transfer-before 0/3 resolved/3 abstain, kernel transfer-after 3/3, retraction 2/2 both, unsupported abstain, S1/model false, manifest/module/guide hashes, no weights, grammar profile unchanged. Suite `V0859-AGENT-ALL-PASS`.

- Ledger SHA-256: `99821c642f23889e3593a0e9f346eac8cef1acc73f02c0bcf87f4c76c543af41`
- Manifest: `9d1eeb43abfbebf110cff1c86dbf85f4284f813578cc7a57a057b8bef512a8a6`
- Report: `out/symbolicization_ablation_0859_report.txt` (root: `/research/dlm_dlm_symbolicization_ablation_0859_report.txt`)
- JSON: `out/symbolicization_ablation_0859.json` (root: `/research/dlm_dlm_symbolicization_ablation_0859.json`)
- Dialogue: `out/symbolicization_ablation_0859_dialogue.txt`
- Ledger root copy: `/research/dlm_dialogue_timeseries_0859.jsonl`
- prereg: `00-prereg-0859.*`

## Honest limits

- NL-only baseline is DLM's small grammar event-memory QA, not an LLM or strong NLU system; the 1/6→6/6 contrast shows symbolicization helps **this DLM**, not that symbolic code universally beats neural NL understanding.
- Benchmark is a controlled six-item fragment; transfer tasks are three unseen grammar patterns with explicit hypothesis registry; retraction tests are synthetic single-fact/single-rule removals.
- Symbolic generation relies on DLM rule grammar/lexicon; unsupported sentences abstain conservatively; no open-domain NLU/full FOL.
