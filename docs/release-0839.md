# DLM v0.0839 — web-searched paper reading and grounded dialogue with Superintelligence-1

Base `dlm_v0.0838` untouched; core 10 files / 2500 lines and grammar profile 15 files unchanged; optional guide profile adds `src/dlm/experiment_guide.l`; external Superintelligence-1 weights only; no `.safetensors` in DLM tree. Runtime `maru_v0.0034`.

## Pipeline

1. **Conversation → needed field.** `data/paper_dialogue_seed_0839.txt` contains the research need (inductive logic programming / deductive rule induction). The host maps this deterministic keyword signal to topic `inductive_logic_programming`; DLM guide command `:papertopic` returns the arXiv query `all:"inductive logic programming"`.
2. **Web search → paper cache.** `tools/fetch_papers_0839.py` queries the arXiv API, downloads 3 open PDFs, extracts text with `pdftotext`, records source URLs and SHA-256 hashes, and builds `data/papers_0839/papers.json` with reading passages and 6 grounded questions:
   - `2102.10556v2` — *Inductive logic programming at 30*
   - `2112.12551v1` — *Preprocessing in Inductive Logic Programming*
   - `1707.02729v2` — *Best-Effort Inductive Logic Programming via Fine-grained Cost-based Hypothesis Generation*
3. **Reading + dialogue.** `tools/run_paper_dialogue_0839.py` presents each fetched passage to Superintelligence-1 (external CPU float32, 72.9M, context 2048); S1 chooses an answer by token log-likelihood. DLM source checker verifies the answer key and exact supporting quote in the passage; on rejection it returns source evidence and allows retry; on success it stores the paper ID in DLM's shared paper library (`:paperstore` / `:paperlibrary`).
4. **Transcript.** `out/paper_dialogue_0839_transcript.txt` contains `DLM-guide`, `Superintelligence-1`, and `DLM-source-checker` turns; root copy `/research/dlm_paper_dialogue_0839_transcript.txt`.

## Observed results

- Fetched papers: **3/3** arXiv open papers; question turns: **6/6 verified**; source quotes grounded **6/6**.
- S1 first-attempt correct: **6/6**; mean attempts **1.000** vs random baseline **2.500**.
- Papers stored in DLM library: **3** (`papers_read=3`).
- CPU-only (`gpu_used=false`); no weights in tree; base v0.0838 hash unchanged.
- Gate `G-DLM-PAPER-DIALOGUE-0839`: **13/13 PASS**; suite `V0839-AGENT-ALL-PASS`.
- Manifest SHA-256: see `out/paper_dialogue_0839_manifest.json`.

## Honest limits

- Reading is passage-grounded and context-bounded: the 72.9M model (max_seq_len 2048) receives selected abstract/excerpt passages (1758–2636 chars), not full PDFs.
- The 6 questions are extractive multiple-choice items whose correct answers appear in the supplied passage; 6/6 accuracy therefore partly reflects context copying. DLM's source checker verifies answer key and exact quote, not scientific correctness or deep reasoning.
- Topic extraction is a deterministic keyword map from the seed conversation, not open-domain NLU. Web fetch is reproducible from cached PDFs/corpus; `--refresh` re-queries arXiv.
- Library counts paper IDs; cross-paper synthesis and free-form open-ended generation were not gated in this version.
