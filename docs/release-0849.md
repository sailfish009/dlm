# DLM v0.0849 — axiom-gated prompt evolution (DLM Horn kernel / Maru VeIR error catching; verified axioms retained)

Base `dlm_v0.0848` ledger/grammar untouched; optional guide profile adds `:axcheck`/`:axreport`; core 10 files /2500 lines and grammar profile 15 files unchanged; external Superintelligence-1 weights only; no `.safetensors`.

## Experiment

Prompt content is built from a candidate axiom pool; S1 proposes one candidate per dialogue turn; DLM verifier accepts/rejects with counterexample/certificate; DLM guide records schema; only verified axioms are retained in the evolving prompt.

Pool: 4 Horn structural axioms (checked by Horn closure kernel) + 4 arithmetic identity candidates (checked by Maru VeIR rewrite certificate/run).

## Observed (v0849, 4 dialogue turns)

- baseline target evaluation (no axioms): first **9/12**, mean checks **1.333**, final 12/12.
- turn1: S1 selected `h_sibling` -> **accepted** (all positives, no negatives); retained in prompt. Target first **5/12**, mean **1.667**.
- turn2: S1 selected `h_transitive` -> **accepted**; retained (2 verified axioms). Target first 5/12, mean 1.667.
- turn3: S1 selected `h_reverse` -> **rejected** by DLM kernel (`missing_anc_a_c`); NOT retained. Target unchanged 5/12.
- turn4: S1 selected `h_onehop` -> **rejected** by DLM kernel (`missing_anc_a_c`); NOT retained. Target unchanged 5/12.
- DLM caught both invalid candidate axioms; only the 2 verified axioms remained in prompt. However prompt injection of retained axiom text degraded target S1 first-attempt from 9/12 to 5/12 (similar generic prompt/context interference observed in v0847). All target evaluations final 12/12 via kernel feedback.
- In this run S1 selected only Horn candidates; Maru VeIR verification code was available but not exercised by selected turns. A dedicated VeIR-candidate follow-up is needed (v0.0850).

## Gate `G-DLM-AXIOM-PROMPT-0849`: 12/12 PASS

Checks ledger prefix v0848 (37 prior records), seq strict, baseline+4 turns, target final 12/12, verdict evidence present, accepted retained/rejected absent, 4 unique selections, manifest/guide hashes, no weights, base grammar untouched. Suite `V0849-AGENT-ALL-PASS`. Ledger SHA-256 `97ee7b075acedeae2ae386c043b674c7b9ce80712fab8fd08489899949d6e84e`; manifest `d636d13184f540e4f30694824df02dcc41e53468313deb35517811a1b4055925`.

## Honest limits

- Axiom gate caught errors and retained only verified axioms, but S1's choices were all Horn candidates; VeIR arithmetic checks not yet exercised in actual dialogue (follow-up v0850).
- Retaining axiom text in prompt again reduced S1 target ranking (9→5), suggesting context/format interference remains a major issue independent of axiom validity.
- No claim that axiom retention improves target score; this version demonstrates error-catching and retention mechanics only.
