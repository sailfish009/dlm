# DLM v0.0850 — Maru VeIR-gated arithmetic prompt axiom dialogue

Base `dlm_v0.0849` ledger/grammar untouched; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`. Core 10 files/2500 lines and grammar profile 15 files unchanged.

## Experiment

Starting from v0849's 2 verified Horn prompt axioms, S1 selects among 4 arithmetic candidate prompt axioms; Maru VeIR verifies via concrete MLIR rewrite certificate/run; only certified identities are retained in prompt; invalid identity is caught and excluded.

## Observed results

| turn | S1 selected | VeIR verdict | evidence | retained prompt axioms |
|---|---|---|---|---:|
| 1 | `v_bad_sub_self` (`x - x = 1`) | **rejected** | actual pre/post = 0, expected = 1; `cert_ok=False` | 2 |
| 2 | `v_mul_zero` (`x * 0 = 0`) | **accepted** | cert-ok, claim matches | 3 |
| 3 | `v_add_zero` (`x + 0 = x`) | **accepted** | cert-ok, claim matches | 4 |
| 4 | `v_mul_one` (`x * 1 = x`) | **accepted** | cert-ok, claim matches | 5 |

- VeIR caught the invalid identity on turn 1 (`veir_check_failed actual_pre=0 actual_post=0 expected=1 cert_ok=False`) and did **not** retain it.
- The 3 sound arithmetic identities were VeIR-certified and retained alongside the 2 prior Horn axioms (5 verified prompt axioms total).
- Target evaluation with retained axioms: S1 first-attempt **5/12**, mean checks **1.667**, final **12/12** via DLM kernel feedback. (Same first/mean as v0849 with only Horn axioms; adding the arithmetic identities did not further change ranking.)
- Ledger: data/dialogue_timeseries_0850.jsonl = v0849 42-record prefix + 4 VeIR turns + 1 target eval = 47 records.

## Gate `G-DLM-AXIOM-VEIR-0850`: 13/13 PASS

Checks: ledger prefix v0849; seq strict; 4 VeIR turns; VeIR evidence present; accepted identities retained / rejected absent; bad_sub_self rejected; 3 sound identities accepted; target final 12/12; 4 unique selections; manifest/guide hashes; no weights; base grammar unchanged. Suite `V0850-AGENT-ALL-PASS`. Ledger SHA-256 `f989f0f79975d51d9dd75323350a80a036423a82c283403518befa7811c78b9f`; manifest `ea2a1d1ce3ea3fb3830d7d17048473d0d21069de5ed8d9aa2ec659cdc2115a86`.

## Interpretation

- The prompt content now follows the intended loop: **S1 proposes → DLM reasoning/kernel or Maru VeIR catches errors → only verified knowledge/logic retained as axioms**; rejected errors are logged but excluded from prompt.
- Both kernel counterexamples (`h_reverse`, `h_onehop`) and VeIR counterexamples (`v_bad_sub_self`) were caught and prevented from entering prompt axioms.
- However, retained axiom text still degraded S1 target ranking (baseline 9/12 vs retained-axiom 5/12); format/context interference remains unresolved. The same 5/12/1.667 persisted after adding 3 arithmetic axioms. Next work should compress axiom presentation (compact schema) and separate context-length effects.
