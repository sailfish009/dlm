# dlm v0.0568

A deductive-learning workbench for the logical kernel, dialogue layer, web
learning, and language acquisition. Knowledge lives as facts, rules and
prohibitions; every change to it is certified or rejected by a small logical
kernel, and can be taken back again. The Maru Lisp runtime/compiler is an
**external dependency** (`/research/maru_v0.0006`, see `MARU_ROOT` below); this
tree focuses on the DLM deductive-learning model itself.

## What it does

- Reads short English sentences into kernel structures (facts, rules,
  exceptions, prohibitions), with a mechanical language layer and a deductive
  language-rule layer for constructions outside the fixed templates.
- Closes a Horn theory with stratified negation and answers queries.
- Admits a rule only when the kernel can certify it: it must add something new,
  must not contradict a prohibition, and must carry a checkable proof.
- Records warrants/provenance and retracts or marks evidence stale when it
  disappears; persists state and replays sentences on load.
- Runs multi-party axiom dialogue (LLM proposal, web evidence, human
  confirm/deny/counterexample, DLM kernel verdict/witness query), with
  content-keyed basis cells and rule-schema transfer.
- Runs a closed web loop in REPL state: cached search, Maru nondeterministic
  choice-stream extraction with support thresholds, kernel consistency gate,
  provenance recording, and mechanical surface answers.
- Runs language acquisition in REPL state: probe/learn/self-test templates,
  plus deductive multi-example generalization with optional literals, literal
  alternatives, negative constraints, counterexample revision, and persistence.
- Runs on the external Maru runtime for execution, HTTPS/DNS/socket support,
  nondeterministic choice/trail, packed arenas and Q16 kernels.

## Quick start

Requirements: standalone Maru tree at `/research/maru_v0.0006`, or set
`MARU_ROOT=/path/to/maru_v0.0006`; `MARU_RUNTIME` can override the binary path.
DLM 0.0568 uses Maru v0.0006 (packed arenas, Q16 kernels, sparse bitset/hash,
best-first search, atomic binary checkpoints, decision-tree dispatch, Undo
Trail, and the additive brevity forms `do`/`let1`/`each`/`:=`/`->`/`->>`/`if*`).
The external Maru gates pass with `V0006-MARU-ALL-PASS` and self-host fixed
point generation 2.

```bash
cd /research/dlm_v0.0568

./repl.sh                 # live English/:command REPL (external Maru runtime)
bash verify_agent.sh      # full DLM agent/offline gate suite (~8 min)
bash verify_all.sh        # agent + offline + TLS + language + secrets suites
```

`tools/maru_env.sh` resolves the external Maru tree and builds the effective
channel: Maru core/language channel files (`MARU_ROOT/channel.lst`) followed by
this tree's DLM-only `channel.lst`. Python tools use `tools/maru_runtime.py`
for the same resolution. Offline agent gates do not require network access.

Latest full verification: `bash verify_agent.sh` ->
**`V0568-AGENT-ALL-PASS`** (`out/verify_agent_0568.txt`).
The latest gates include `G-BASIS-CELL`, `G-AXIOM-DIALOG`, `G-AXIOM-REPL`,
`G-DLM-BREVITY`, `G-AXIOM-PERSIST`, `G-AXIOM-TRANSFER`, `G-AXIOM-BENCH`,
`G-WEB-LOOP`, `G-LANG-LOOP`, `G-DED-LANG`, plus the existing kernel, parser,
proof, negation, persistence, language, routing and packed-grid gates.

## REPL commands

Existing agent commands include `:observe`, `:retract`, `:query`, `:yes`,
`:no`, `:cand`, `:warrant`, `:stale`, `:sources`, `:revise`, `:gate`,
`:save`, `:load`, `:status`, `:ask`, `:round`, `:help`, `:quit`.

Newer modules add:

- `:axiom llm|web|confirm|deny|counterexample|query|summary|refresh|verdict|log|prove|form TAG ...`
  — multi-party axiom dialogue; `verdict` exposes the DLM kernel verdict;
  `prove` returns kernel proof results; `form` returns a homoiconic `un` form.
- `:websearch QUERY` / `:websearch-det QUERY` / `:webask TOPIC`
  — nondeterministic vs deterministic cached web extraction and surface answer.
- `:langloop`, `:langstatus`, `:langparse SENTENCE...`,
  `:langsay PRED A1 A2`, `:langselftest`
  — probe/learn/self-test language template loop.
- `:dlmode 0|1`, `:dlpos PRED A1 A2 SENTENCE...`, `:dlneg SENTENCE...`,
  `:dlparse SENTENCE...`, `:dlsay PRED A1 A2`, `:dlstatus`
  — deductive language-rule filling (one-shot baseline vs generalization +
  negative revision).

All of these run through the actual Maru runtime/REPL stdin loop; `repl.sh`
loads the same channel and accepts the commands interactively.

## How to read the repository

- `src/dlm/` — logical kernel: terms, closure, negation, proof search,
  admission, meta rules, basis cells, spatial/axiom/inference/negation/audit
  modules, packed search and conditional routing, plus the language-to-kernel
  layer in `src/dlm/lang/` (`deep_sem`, `open_sem`, `fgrammar`, `surface`,
  `morphgen`, ...).
- `src/dlm/basis_cell.l` — content-keyed basis cells (FNV-1a of canonical rule
  schema), packed arena/checkpoint, stale/retract weight updates.
- `src/dlm/web_corpus.l`, `src/dlm/web_loop.l` — cached web fixture and
  nondeterministic extraction/kernel/answer loop.
- `src/dlm/lang_loop.l` — probe/learn/self-test surface template acquisition.
- `src/dlm/lang_deduce.l` — deductive template hypotheses with optional
  literals/alternatives, negative constraints and counterexample retraction.
- `src/agent/` — dialogue layer (REPL, commands, model path, witness queries),
  axiom dialogue, and driver scripts for the REPL benchmark gates
  (`axiom_*`, `web_loop_run.l`, `lang_loop_run.l`, `lang_deduce_run.l`, ...).
- `src/` — C/Python research harnesses and experiments for the deductive
  learning model; `data/` — web/language fixtures (`geo_0528_facts.l`,
  `langloop_seed.l`, ...).
- `tools/` — DLM utilities, proxy, corpora, external Maru resolution helpers,
  benchmark runners (`run_axiom_repl_bench.py`, `run_web_loop_bench.py`,
  `run_lang_loop_bench.py`, `run_ded_lang_bench.py`), and the REPL session
  renderer (`make_png_learning.py`).
- `docs/release-0xxx.md` — release notes; `docs/prereg-0xxx-*.sha256` —
  pre-registration hashes; `docs/demo/` — recorded sessions.
- `/research/maru_v0.0006` (default `MARU_ROOT`) — separated Maru
  implementation; DLM uses it only through the external runtime/channel
  interface.

## Recorded experiments (0.0561–0.0568)

| version | experiment | observed result | gate |
|---|---|---|---|
| 0.0561 | content-keyed basis cells + geo LOOCV | TP3/FP0/FN0, 1 merged cell; shuffled 0 cells/TP0/FN3 | `G-BASIS-CELL` |
| 0.0565 | axiom REPL state persistence + noisy multi-party held-out + schema transfer | aligned P/R/F1=.750/.750/.750; shuffled .250/.250/.250; persisted 8/8 | `G-AXIOM-PERSIST/TRANSFER/BENCH` |
| 0.0566 | cached web search -> nondet extraction -> kernel -> answer | det TP4/FP3 P=.571 R=.500; nondet TP8/FP0 P=1.000 R=1.000; 3 surface answers roundtrip | `G-WEB-LOOP` |
| 0.0567 | REPL language probe/learn/self-test + persistence | baseline 0/8; acquire 8/8 (4 probes/4 learns); shuffled 0/8; persisted 8/8 | `G-LANG-LOOP` |
| 0.0568 | deductive multi-example LGG + negative revision | mechanical 2/8; one-shot 5/8; deductive 8/8; retraction status `(2,4,3,1,1)`; persisted 8/8 | `G-DED-LANG` |

## Latest REPL learning dialogue (PNG)

![DLM REPL learning dialogue](docs/demo/dlm_repl_learning.png)

This image is rendered from an actual `./repl.sh` session on the external Maru
v0.0006 runtime (`python3 tools/make_png_learning.py`):

- `:websearch water` -> nondeterministic choice-stream extraction admits 3
  corroborated facts; `:webask water` answers with mechanical surface sentences.
- `:dlpos` / `:dlneg` -> deductive language rules learn optional literals
  (`OPT(really)`) and alternatives (`ALT(of|from)`); a noisy rule is retracted
  by `:dlneg`; held-out `:dlparse`/`:dlsay` commands understand/generate
  `depend(erin,frank)` and `madeof(chair,metal)`.
- Final status: rules 2, positives 4, negatives 3, revisions 1, mode 1.

Transcripts: `docs/demo/dlm_learning_session.txt` (readable) and
`docs/demo/dlm_learning_session_raw.txt` (raw Maru REPL bytes).

An earlier three-way dialogue session (human + model + kernel) is also in
`docs/demo/`:

![dlm repl demo](docs/demo/dlm_llm_repl.png)

The model is a participant, not an oracle: its replies go through the same
parser and kernel as typed English, while mechanical parsing/generation and
deductive language rules provide the structured language layer.

## Limits

- General open-domain language understanding is not solved: the mechanical
  layer covers fixed templates; the learned language rules currently use
  small constructions and accepted optional/alternative patterns.
- The 0.0565–0.0568 benchmarks are deterministic integration fixtures and do
  not constitute statistical generalization claims. Web gates use a local
  cached fixture; live HTTPS/DNS/socket paths exist separately in Maru.
- Background inference/revision uses local kernel/roundtrip checks; broad
  autonomous grammar-space search, self-generated counterexamples and
  large-scale curriculum remain future work.
- The model path (`:ask`/proxy) is exercised manually; automated gates stay
  offline. Live page fetching has trust-anchor/provenance constraints.
- Maru compiler/evaluator development lives in `/research/maru_v0.0006`;
  this tree contains no Maru source or runtime binary.

## Latest release notes

- `docs/release-0568.md` — deductive language-rule filling in the Maru/DLM REPL
  (`00-prereg-0568.sh`, `G-DED-LANG`).
- `docs/release-0567.md` — REPL probe/learn language acquisition
  (`00-prereg-0567.sh`, `G-LANG-LOOP`).
- `docs/release-0566.md` — cached web search/nondet extraction loop
  (`00-prereg-0566.sh`, `G-WEB-LOOP`).
- `docs/release-0565.md` — axiom state persistence, noisy dialogue benchmark,
  schema transfer (`00-prereg-0565.sh`, `G-AXIOM-*`).
