# DLM v0.0840 — deductive-field paper reading and grounded dialogue with Superintelligence-1

Base `dlm_v0.0839` untouched; this version corrects the paper corpus topic from **inductive** logic programming (v0.0839) to **deductive** learning/reasoning/verification. Core 10 files / 2500 lines and grammar profile 15 files unchanged; optional guide profile adds `src/dlm/experiment_guide.l`; external Superintelligence-1 weights only; no `.safetensors` in DLM tree. Runtime `maru_v0.0034`.

## Pipeline

1. **Conversation → deductive field.** `data/paper_dialogue_seed_0840.txt` expresses the need for deductive structure discovery / deductive learning. Host extracts topic `deductive_learning`; DLM guide `:papertopic` returns arXiv query `all:deductive AND all:learning`.
2. **Web search → deductive paper cache.** `tools/fetch_papers_0840.py` queries arXiv API, downloads 3 open PDFs, extracts text via `pdftotext`, records source URLs and SHA-256, and builds `data/papers_0840/papers.json` with reading passages and 6 grounded questions:
   - `2308.07336v3` — *Learning Deductive Reasoning from Synthetic Corpus based on Formal Logic*
   - `1804.01186v2` — *Neural-Guided Deductive Search for Real-Time Program Synthesis from Examples*
   - `2503.07096v1` — *Correctness Learning: Deductive Verification Guided Learning for Human-AI Collaboration*
3. **Reading + dialogue.** `tools/run_paper_dialogue_0840.py` presents each fetched passage to Superintelligence-1 (external CPU float32, 72.9M); S1 chooses answers by token log-likelihood. DLM source checker verifies answer key and exact supporting quote in the passage; on rejection returns source evidence and allows retry; on success stores the paper ID in DLM's shared paper library (`:paperstore` / `:paperlibrary`).
4. **Transcript:** `out/paper_dialogue_0840_transcript.txt` (root copy `/research/dlm_deductive_paper_dialogue_0840_transcript.txt`).

## Observed results

- Fetched papers: **3/3** deductive arXiv papers; question turns: **6/6 verified**; source quotes grounded **6/6**.
- S1 first-attempt correct: **5/6**; DLM source-evidence feedback recovered the one initial error (`ngds_q2`, attempt 2); mean attempts **1.167** vs random baseline **2.500**.
- Papers stored in DLM library: **3** (`papers_read=3`).
- CPU-only (`gpu_used=false`); no weights in tree; base v0.0839 hash unchanged.
- Gate `G-DLM-DEDUCTIVE-PAPER-0840`: **13/13 PASS**; suite `V0840-AGENT-ALL-PASS`.
- Manifest SHA-256: see `out/paper_dialogue_0840_manifest.json`.

## Correction note

v0.0839 accidentally searched `all:"inductive logic programming"` and used ILP papers. The current research target is **deductive** structure discovery, so v0.0840 replaces the query/corpus with deductive learning/reasoning/verification papers and keeps the same grounded dialogue/source-check protocol. v0.0839 remains an unchanged reference tree.

## Honest limits

- Reading is passage-grounded and context-bounded: the 72.9M model (max_seq_len 2048) receives selected title+abstract+excerpt passages (2543–2614 chars), not full PDFs.
- Questions are extractive multiple-choice with correct answers present in the supplied passage; high accuracy partly reflects context copying. DLM verifies answer key and exact source quote, not scientific correctness or deep reasoning.
- Topic extraction is a deterministic keyword map from seed dialogue, not open-domain NLU. Web fetch is reproducible from cached PDFs/corpus; `--refresh` re-queries arXiv.
