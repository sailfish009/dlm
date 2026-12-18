# dlm 0.0560

A deductive-learning workbench for the logical kernel, dialogue layer and hold-out truth checks.
Knowledge lives as facts, rules and prohibitions; every change to it is certified or rejected by a
small logical kernel, and can be taken back again. The Maru Lisp runtime/compiler is now an
**external dependency** (see `MARU_ROOT` below); this tree focuses on the DLM deductive-learning
model itself.

## What it does

- Reads short English sentences into kernel structures (facts, rules, exceptions, prohibitions).
- Closes a Horn theory with stratified negation and answers queries.
- Admits a proposed rule only when the kernel can certify it: it must add something new, must not
  contradict a prohibition, and must come with a checkable proof.
- Records *why* each rule was admitted (its evidence) and reports or withdraws it when that
  evidence disappears.
- Keeps a small dialogue: you can type sentences, observe facts, ask a model for a rule, and the
  system can ask you about an atom that separates competing hypotheses.
- Runs on the external Maru runtime for execution and HTTPS/DNS/socket support; the DLM tree
  contains no Maru source or Maru runtime binary.

## Quick start

Requirements: the standalone Maru tree at `/research/maru_v0.0002` (or set
`MARU_ROOT=/path/to/maru_v0.0002`; `MARU_RUNTIME` can override the binary path).
DLM 0.0558 uses Maru v0.0002 packed arenas, Q16 kernels, sparse bitset/hash,
best-first search, atomic binary checkpoints, decision-tree dispatch and Undo Trail.

```bash
cd /research/dlm_v0.0558

./repl.sh                 # English sentence REPL (external Maru runtime)
bash verify_agent.sh      # DLM agent/offline gate suite
bash verify_all.sh        # DLM suites + external Maru dependency check
```

The helper `tools/maru_env.sh` resolves the external Maru tree and builds the effective channel:
Maru core/language channel files (`MARU_ROOT/channel.lst`) followed by this tree's DLM-only
`channel.lst`. Python tools use `tools/maru_runtime.py` for the same resolution.
`verify_net.sh` is the separate external-network/TLS suite (`verify_all.sh` stays offline except
its local-socket/offline DLM stages).

A recorded three-way session (human + model + kernel) is in `docs/demo/`:

![dlm repl demo](docs/demo/dlm_llm_repl.png)

The session shows the loop from several sides: typed English and a constrained model reply are
ingested, free model prose is declined, the system asks the human for one atom that separates
competing hypotheses (`:query` / `:yes`), a model-proposed rule is admitted with a recorded warrant,
a prohibition rejects a conflicting sentence, and retracting a fact makes the rule's evidence
report as stale. The model is a participant, not an oracle: its replies go through the same parser
and the same kernel as typed English.

## How to read the repository

- `src/dlm/` — the logical kernel: terms, closure, negation, proof search, admission, meta rules,
  spatial/axiom/inference/negation/audit modules, and the language-to-kernel layer (`src/dlm/lang/`).
- `src/agent/` — the dialogue layer (REPL, commands, model path, witness queries) and DLM fixtures.
- `src/` — C/Python research harnesses and experiments for the deductive-learning model.
- `tools/` — DLM utilities, proxy, corpora and external Maru resolution helpers.
- `docs/release-0xxx.md` — one short note per DLM version, in order; `docs/demo/` — recorded sessions.
- `/research/maru_v0.0002` (default `MARU_ROOT`, or `maru_v0.0001`) — the separated Maru
  implementation and its own `maru_dialect.md`; DLM uses it only through the external
  runtime/channel interface.

## Limits

- Understanding is limited to the supported sentence templates; anything else is declined rather
  than guessed.
- The model path is exercised by hand (a proxy plus credentials); the automated checks stay offline.
- Fetching a page currently needs an IP address and a pinned certificate, not a public trust chain.
- Maru compiler/evaluator development is no longer in this tree; see `/research/maru_v0.0001`.

## dlm 0.0561 addendum
- Added `src/dlm/basis_cell.l`: content-keyed basis cells (FNV-1a of canonical
  rule schema) born/merged from kernel-certified `admit-rule`, stored in Maru
  v0.0002 packed BASIS-CELL arena (Q16 weight, visits/accepts, state, key/parent,
  warrant, provenance count, stale), O(1) hash index, metadata store, stale/retract
  weight decay via `warrant-stale-why`, and atomic grid+meta checkpoint.
- Added `data/web/geo_0528_facts.l` (65 facts from geo_0528.jsonl) and
  `src/agent/test_basis_cell.l`; gate `G-BASIS-CELL` in `verify_agent.sh`.
- Observed: geo 3-fold LOOCV TP3/FP0/FN0, one merged cell (visits/accepts 3,
  weight 196608); dialogue birth/merge/checkpoint; :retract stale weight drop
  and route removal; shuffled-observation control 0 cells/TP0/FN3.
  `bash verify_agent.sh` -> `V0561-AGENT-ALL-PASS`.
