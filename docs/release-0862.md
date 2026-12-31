# DLM v0.0862 — web dialogue → symbolic dialogue policy → NL response pipeline

Base `dlm_v0.0861` ledger/grammar profile untouched; reference trees untouched; deterministic arm uses **no S1/model** (`s1_used=false`, `model_loaded=false`); no `.safetensors`. Grammar profile 15 files unchanged; optional guide module `src/dlm/dialogue_policy.l` added (loaded after `symbolic_code.l` in `channel_guide.lst`).

## Web-dialogue symbolic learning

- Cached web dialogue corpus: `data/conv_web/cache/dialogue_1..10.txt`; `:webload 10` → 10 pages, 221 turns, 191 pairs, 54 QA, 245 verified records.
- New `:dlplearn` builds a symbolic policy index from valid web dialogue pairs:
  - symbolic frame = intent (`wh_where`/`wh_what`/`wh_how`/`wh_about`/`yesno_question`/`greeting`/`thanks`/`statement`) + rooted content tokens;
  - learned index = frame + source prompt + web response;
  - `:dlpask` maps a new NL prompt to its symbolic frame and selects the best learned policy with same intent and content overlap; zero overlap → `none|no_symbolic_match` (abstain).
- Pipeline: NL prompt → symbolic frame → policy match → NL response; if no match → existing `:gtalk` fallback.

## Deterministic results

- Paraphrase probes (8) derived from cached web QA pairs:
  - exact `:webask` retrieval hits: **0/8** (paraphrases do not exact-match cached prompts)
  - symbolic policy `:dlpask` keyword-grounded correct: **8/8**
  - grammar `:gtalk` OFF pipeline correct: **0/8**
  - symbolic web-policy ON pipeline correct: **8/8**
- Off-domain prompt `"What is the capital of Mars?"`: `:webask` hit false, `:dlpask` hit false (abstain); fallback returns grammar response.
- Gate `G-DLM-WEB-POLICY-0862`: **12/12 PASS**; suite `V0862-AGENT-ALL-PASS`.
- Ledger: data/dialogue_timeseries_0862.jsonl = v0861 146-record prefix + 6 condition records + summary = **153 records**.
- Ledger SHA-256: `7986b692f070b8e9df35588035b9e431d3a94f0236025acb658b20a7b85df84a`
- Deterministic manifest: `158560c6bc32bfea578fc55dd257eb9de1aaeb88942a6e416f6663d164e5c6e8`

## Fresh qwen4-max Turing web-policy ON/OFF — both negative

- OFF: machine, confidence 93, human_likeness 2, coherence 2, 6 turns.
- ON: machine, confidence 94, human_likeness 2, coherence 2, 7 turns.
- Different judge question paths; both negative. Web-policy routing improves covered paraphrased web-dialogue prompts (8/8) but does not by itself improve open-domain Turing human-likeness, where most judge turns fall outside the cached web-dialogue policy/grammar coverage or require persona/context tracking.
- Fresh transcripts: `out/turing_webpolicy_0862.txt`, `out/turing_webpolicy_0862.json`; fresh manifest `out/turing_webpolicy_0862_manifest.json`.

## Honest limits

- Learned policy is a symbolic frame/intent + content-token overlap index over a small cached web dialogue corpus (10 Taxi Language dialogues); it is not general open-domain dialogue policy induction or neural training.
- Paraphrase probes derive from dialogue pairs in the same cached corpus; exact responses come from web examples; the gain measures symbolic frame generalization over exact normalized retrieval, not unseen-domain response generation.
- Fresh qwen4-max Turing remains negative; broader web dialogue corpus/licensed data, better context/persona state and response policy learning are needed for open-domain improvement.
