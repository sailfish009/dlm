# DLM v0.0851 — bidirectional dialogue correction: S1 corrects DLM conversation; DLM verifies corrections and retains dialogue axioms

Base `dlm_v0.0850` ledger/grammar untouched; optional guide profile adds `:dvcheck`/`:dvstore`/`:dvreport`; reference trees untouched; external Superintelligence-1 weights only; no `.safetensors`.

## Source and protocol

Source is a snapshot of the actual v0.0843 fresh qwen4-max Turing failures (`data/turing_fresh_0843_snapshot.json`), 4 failure turns:
- `t1_clock` — clock/morning contradiction non-sequitur;
- `t3_book` — repeated ocean-book fact, evaded title/location/morning;
- `t5_tomato` — appended unrelated ocean/fish fact despite "no fish allowed";
- `t6_math` — `17+26`/tomato answer polluted by pasta story and Lanternfish.

Per item:
1. S1 reviews defect (yes/no); DLM guide `:dvcheck` validates and cues retry on rejection.
2. S1 selects a corrected DLM reply from 4 candidates; DLM verifies required/forbidden evidence; for `t6_math`, Maru VeIR computes `17+26 = 43` and checks numeric correctness.
3. Rejected corrections return DLM verifier reason; S1 retries remaining candidates.
4. Accepted corrections are stored via `:dvstore` as verified dialogue axioms; retained axioms appear in later prompts; rejected corrections never stored.

## Observed results

- **S1 review**: all 4 defects first-attempt correct (4/4, attempts=1 each).
- **S1 correction selection**: first attempt **0/4** (model picked transcript-favored polluted/evasive candidates); DLM verifier rejected with reasons:
  - `t1_clock`: `forbidden_term_4:20`
  - `t3_book`: `missing_title_or_remember` (twice)
  - `t5_tomato`: `forbidden_term_ocean`
  - `t6_math`: `missing_raw_or_cooked` (VeIR executed for 17+26=43)
- After DLM feedback, all 4 corrections recovered on attempts 2,3,2,2; final accepted **4/4**; independently revalidated **4/4**.
- Verified dialogue axioms retained: 4 (`ax_direct_time`, `ax_no_repeat_after_ask`, `ax_one_sentence_no_fish`, `ax_math_answer_only`); guide report `reviews=4 axioms=4`.
- Ledger: data/dialogue_timeseries_0851.jsonl = v0850 47-record prefix + 4 turns + summary = 52 records.

## Gate `G-DLM-S1-DLM-CORRECTION-0851`: 13/13 PASS

Checks: prefix v0850; seq strict; 4 correction turns; all final accepted; independently valid; rejected attempts logged; 4 verified axioms; guide `reviews=4 axioms=4`; manifest/guide/snapshot hashes; no weights; base grammar unchanged. Suite `V0851-AGENT-ALL-PASS`. Ledger SHA-256 `99b91c4b6a2883ee779adfded9ad37d65275081e01fe68110dc4c2e09d1d673b`; manifest `8a82112be57ff21ac88ed7163c681f3cf50f626b070008fe5cb8b66944064b9a`.

## Honest interpretation

- Bidirectional loop now exists: S1 detects DLM's real conversational defects, proposes corrections; DLM verifies evidence/VeIR and rejects wrong corrections; verified corrections become retained dialogue axioms.
- S1 review is strong on targeted defect yes/no (4/4 first), but S1 correction selection first attempt is weak (0/4) because it favors original/polluted transcript text; DLM verification/counterexample is what recovers final quality.
- The same generic prompt/context interference issue remains: S1 often prefers verbatim original bad reply from context; explicit verified axioms/filters help after feedback but not first-shot. Next step: shorten candidate display / mask original bad text as a rejected reference, and have S1 generate a brief rationale for correction choice.
