# dlm 0.0513

A native deductive-learning workbench on the **Maru** Lisp runtime. Everything runs on CPU:
no GPU, no Python ML stack, no external libraries inside the Maru binary.

It has three layers:

1. **A deductive kernel** (`src/dlm/*.l`) — terms, atoms, rules, facts, unification, Horn closure
   with stratified negation, budgeted SLD proof search, proof certificates, rule admission and
   retraction.
2. **A learning/agent layer** (`src/agent/agent.l`) — a closed loop: propose a rule, let the kernel
   certify or reject it, track a *warrant* for every admitted rule, and retract when the evidence
   goes away. Drive it from `(dlm 'op ...)` or from the English sentence REPL (`./repl.sh`).
3. **A measured experiment** (`src/*.c`, `src/measure.py`) — rule-based theory revision scored
   against backpropagation on a kernel-verified basis.

The Maru dialect used here (Arc surface, Shen-style pattern matching, `clause`) is documented in
[`maru_dialect.md`](maru_dialect.md).

---

## Status: small today, built to compound

The loop is deliberately asymmetric: **admitting is expensive, retracting is cheap and verified.**
Admission needs non-vacuity, no counterexample, and a checkable certificate; retraction is one
operation followed by a regression check.

| Capability | Scale today |
|---|---|
| Read controlled sentences into kernel structures | 5 templates, 3 users / 2 acts / 4 resources / 1 state |
| Close a Horn theory and answer queries | closure over facts + rules, budgeted; stratified negation |
| Admit a rule only if certified | non-vacuous, counterexample-free, `p-proof-check` passes |
| Track why a rule was admitted | warrant tier `base`/`chained`, dependency rule set, depth, certificate atoms |
| Report or withdraw a rule whose evidence is gone | staleness (`rule`/`fact`/`supported`) + mode 0/1 |
| Generate rule candidates | `meta.l`: memorize, `lg` (LGG), `delete`, **`compose`** (body-condition synthesis) |
| Narrow candidates by asking | closure-difference query loop (0499), 2 queries vs 10 pre-given counterexamples |
| Call an external LLM | Maru's own TCP socket → local proxy → HTTPS; TLS 1.2 + pinned certificate in-process |
| Read HTTPS pages into the kernel | tag-strip → same atom set as typed input (gates `V0513-ATOMS`) |
| Speak a canonical atom back to surface tokens | same 5 templates, round trip 9/9 |
| Record a three-way demo | human + `deepseek-v4.1-flash-1214` + kernel, `docs/demo/dlm_llm_repl.png` |

### What it cannot do yet

- Understand general English. Anything outside the five templates abstains.
- Rank candidates under **incomplete** negative evidence — when several candidates are admissible
  and no distinguishing atom exists (the "no distinguishing atom" case), selection is undefined.
- Compile a learned theory into a Maru program (the theory is data interpreted by proof search).
- Hold a tool loop with the model (no tool schema, no tool-result messages).
- Terminate general TLS trust chains other than the pinned certificate anchor.

---

## Quick start

```bash
cd /research/dlm_v0.0513

bash verify_all.sh        # everything, ~6 min: agent 57 + offline + TLS + lang + secrets + self-host
bash verify_agent.sh      # agent gates only (66, offline)
bash verify.sh            # offline experiment + agent + lang + secrets
bash verify_tls.sh        # TLS 1.2 handshake + HTTPS + tag-strip + atom identity (9 blocks)
bash tools/selfhost_fixedpoint.sh   # Maru rebuilds itself to a fixed point
```

### The English sentence REPL

```bash
./repl.sh
```

```
alice can read report                         -> (ingested r1 facts 1 rules 0 atoms 1)
:observe a b                                  -> (ok facts 1)
:round                                        -> model proposes a rule, kernel verdict
no one can write report                       -> (ingested r4 prohibitions 3)
alice can write report                        -> (reject conflict (atom can (alice write report)))
:status                                       -> facts/derived/rules/negs/guards/sentences/fromModel
```

One line is one utterance or one command (a line starting with `:`). Commands:

| command | effect |
|---|---|
| `:ask <prompt>` | ask the LLM; reply lines go through the same parser/kernel; turns tagged `m` (model) |
| `:round` | ask the LLM for a `HEAD:BODY1,BODY2` rule; parse; `admit-rule` |
| `:observe A B` | add a `parent(A,B)` fact |
| `:warrant` | show warrant records (tier, dependency rules, certificate atoms) |
| `:stale` | show rules whose evidence is missing or rederivable |
| `:revise on\|off` | late prohibitions revise instead of rejecting |
| `:gate on\|off` | kernel prohibition gate on/off |
| `:save <path>` / `:load <path>` | persist / replay the basis and the sentence log |
| `:status` / `:help` / `:quit` | status, command list, stop |

`Ctrl-D` ends the session and prints the learned state. The same path is available non-interactively
with `(dlm 'read "<sentence>")` and `(dlm 'read-file "<path>")`.

### Three-way demo (human + LLM + kernel)

![dlm repl: English sentences and a live model](docs/demo/dlm_llm_repl.png)

Recorded against `deepseek-v4.1-flash-1214` through the local proxy
(`docs/demo/llm_session.txt`, regenerate with `python3 tools/make_png_llm.py`):

- `alice can read report` — typed English is tokenised inside Maru and admitted by the kernel.
- `:ask In one short English sentence, state that alice may read the report.` — the model answers
  *"Alice may read the report."* and the kernel **abstains**: the reader requires exact vocabulary.
- `:ask ... using only these tokens: bob can read summary` — the same model, constrained, answers
  `bob can read summary`; ingested with a model turn (`m`) so `fromModel` counts it.
- `:round` (before any parent facts) — the model proposes `grandparent:parent,parent`; the kernel
  **rejects it as vacuous** (`reject vacuous`): with no facts the rule adds no atom.
- `:observe a b` / `b c` / `c d` — the human supplies the missing parent facts.
- `:round` again — the same proposal is now **admitted** (`accept 2`) with a warrant
  (`tier base`). This is the dialogue-driven loop: model proposes → kernel rejects → human supplies
  evidence → model re-proposes → kernel admits.
- `no one can write report` adds three prohibitions; `alice can write report` is **rejected**.
- `:status` — `facts 3 derived 13 rules 3 negs 3 guards 0 sentences 3 fromModel 1`.

The model is a participant, not an oracle: every reply goes through the same parser and the same
kernel as a typed sentence.

---

## The deductive-learning loop

```
facts / sentences ──► kernel closure ──► candidate rule (meta.l)
                                             │
                        admit-rule ◄─────────┘   (non-vacuous, no counterexample,
                            │                    p-proof-check certificate)
                            ├─ accept ──► warrant (tier base/chained, deps, certificate atoms)
                            └─ reject ──► vacuous / counterexample / no-certificate / exhausted

later: fact or rule retracted ──► warrant staleness (rule | fact | supported)
                                  ├─ mode 0: report only
                                  └─ mode 1: withdraw (cascade to fixed point)
```

Measured milestones (each has a release note under `docs/release-0xxx.md` and a gate):

| release | result |
|---|---|
| 0489 | validators single-sourced; boundary crash closed (`G-DUP`) |
| 0490→0491 | proof search reached derived predicates in body position; `closure == provable` 18/18 |
| 0492 | warrant keyed by rule content; chain depth `(0 1 2)`; `G-UNIQUE` gate hygiene |
| 0493 | staleness reporting; `audit?` has zero discriminating power at admission (negative) |
| 0495→0496 | over-withdrawal confirmed, then fixed: judge by the leftover theory's closure |
| 0497 | `meta.l` operators cannot propose an admissible rule (`lg` 10 proposals, 0 admitted) |
| 0498 | `meta-compose`: 3 proposals → 3 admitted, acc 10; precision depends on counterexample completeness |
| 0499 | closure-difference query: 2 queries to converge from zero counterexamples (vs 10 pre-given) |
| 0504 | decomposition rules became a data library (`data/lang/decomp_rules.l` + `decomp.l`); `fgrammar`/`fgw` back in the channel |
| 0505 | decomposition observations → basis axioms admitted via `admit-rule` (warrants base); held-out 0/4 → 4/4; experience log replay |
| 0506 | 7 spatial libraries (`grid2`/`grid3`/`torus2`/`sparse`/`nbhd`/`layer3`/`matrix`) + weights as kernel facts |
| 0508 | 3 families; feature-conditional weights: static 30 / pooled 12 / bucket 6 / learned 6 |
| 0509 | raw integer features + 6×5 integer linear weights learned from kernel verdicts — OOD 4 (size), 2 (noise) vs bucket 11/10 |
| 0510 | imbalance 8:2:2 (sum 6→10, perceptron stays 6); 3-family noise exposes the `n-2hop` confounding |
| 0511 | candidate-order ranker in `p-rule-candidates`: probes 2140 → 316 (order-insensitive, matches best static heuristic) |
| 0512 | `defdata` + `match-data`: sum types with expansion-time exhaustiveness (deduce 4-outcome, STALE 4-verdict) |

### The three surfaces and the synergy measurement (0500/0501)

Three dialable surfaces are available (all documented in `maru_dialect.md`):

- **Arc** — `[...]` implicit lambdas (`_`, `_1.._3`), `fn`/`def`/`mac`/`with`/`aif`/`awhen`,
  combinators `keep/rem/some/all/dedup/mappend`.
- **Shen pattern** — `match` (compiled by `patc.l`, 0 interpreter steps), `match-case`/`pat-match`
  (`pattern.l`, runtime interpreter).
- **Shen clause** — `(clause HEAD <- BODY ...)` for rule construction.

Measured on two 7-arm workloads: token savings are **exactly additive** (gap 0 for all
combinations; workload A 200 → 107 tokens = −46.5%; workload B 168 → 81), load time identical
(125–128 ms), runtime identical (853–939 ms). No superadditivity: each surface rewrites a different
node and none produces a template another rewrites — except one interference: `[...]` inside a
`match` pattern position is read first by the reader and silently becomes a literal pattern
(`G-SYNERGY`).

---

## Decomposition rules as a library (0504)

`data/lang/decomp_rules.l` holds the five sentence templates as data records
`(kind tpl sem pattern)` plus `*dr-vocab*`; pattern items are `"literal"`, `(slot NAME KIND)`,
`(cat clause)`, `(split "lit" LHS RHS)`. `src/dlm/lang/decomp.l` interprets them:
`dr-term` returns the same 5-field result as `deep_sem`'s `ds-term` and `dr-cert` returns
`(tpl consumed bindings)`. `G-DECOMP` asserts identical results on 5 sentences + 7 abstain inputs.
`fgrammar.l` (feature grammar) is back in the channel with `fgw.l` forward declarations
(`G-FGRAMMAR`: declaration → recognizer accepts `cat`, rejects `the`).

## Basis axioms and experience (0505)

Decomposition observations become kernel facts (`in_slot(kind, word)`), candidate axioms
`K(X) :- in_slot(K, X)` are admitted only through `admit-rule` (warrants `base`), and derived classes
extend the decomposition vocabulary. Measured: held-out 0/4 → 4/4, negative controls stay 0, a noisy
observation is rejected `(reject counterexample)`, retraction drops derived atoms 1 → 0, and an
append-only experience log (7 entries) replays to the same 4/4 (`G-BASIS`).

## Spatial libraries and nondeterministic weights (0506–0510)

`src/dlm/spatial.l` provides seven 2D/3D libraries with index invariants (`grid2`, `grid3`,
`torus2`, `sparse`, `nbhd`, `layer3`, `matrix`), `choose-all` and an explicit agenda (`ag-run`).
Candidate cells are ranked by `pref(feat, cell, score)` **facts derived from kernel verdicts**.
Measurements: 3-family mixed held-out attempts static 30 / pooled 12 / bucket 6 / learned 6
(`G-WEIGHT`); raw integer features `(1, n-2hop, max-out, max-in, n-edges)` with a 6×5 integer
matrix trained by perceptron from the kernel verdict alone give size-OOD 4 and noise-OOD 2
(`G-LINEAR`); imbalance 8:2:2 degrades the 1-pass sum rule (6 → 10) while the perceptron stays 6
(`G-LINEAR2`); the `n-2hop` feature is confounded by a single extra edge.

## Proof-search candidate ranker (0511)

`p-rule-candidates` in `src/dlm/proof.l` sorts candidates by `dot(*rl-w*, feats)` when `*rl-on*` is
set (`(1, body length, fact-supported literals, recursive)`). Trained by integer perceptron on
"cost if this candidate is tried first" from the kernel's own proof cost, it learns `(0 -1 1 -1)`.
Held-out (depths 5–7 × 4 input orders): input order 2140 probes → **316**, equal to the oracle
ordering and to the best static heuristic (H3 316; single heuristics 1126/1168) — the ranker makes
the search order-insensitive (`G-RANKER`).

## Sum types with expansion-time exhaustiveness (0512)

`src/maru/source/adt.l` adds `defdata` and `match-data`: patterns are desugared at load time into
`let` + nested `if` with constructor argument binding; a missing constructor (without a `_` clause)
fails at expansion (`match-data: non-exhaustive TYPE missing CTOR`, load rc 18). Applied to
`deduce.l` (`DEDUCE-RESULT`: ok/no-match/exhausted/invalid) and `agent.l` (`STALE`:
none/supported/fact/rule); two negative fixtures assert the load failure (`G-ADT`).

---

## What is actually verified

`bash verify_all.sh` runs every suite and prints `SYNERGY-ALL-PASS` (see 0502/0503/0513).

### Agent gates (`verify_agent.sh`, 66, fully offline)

| group | gates |
|---|---|
| kernel & language | `G-INGEST` `G-SENT` `G-READ` `G-READ-FILE` `G-REPL` `G-REPLSH` `G-REPL2` `G-CMD` `G-CMD-PERSIST` `G-CMD-QUIT` `G-PARSE` `G-CERT` |
| negation & guards | `G-NEG` `G-NEG-RULE` `G-NEG-PERSIST` `G-NEG-ORDER` `G-RETRACT-TURN` `G-ADMIT-NEG` `G-GUARD` `G-GUARD-RETRACT` `G-GUARD-LOAD2` `G-GUARD-ORDER` `G-UNSTRAT` |
| admission & persistence | `G-ADMIT` `G-ADMIT-EXH` `G-PERSIST` `G-BOUNDARY` `G-DUP` |
| warrant | `G-WARRANT` `G-STALE` `G-WITHDRAW` `G-REDERIVE` |
| deduction & meta | `G-DEDUCE` `G-META` `G-DUAL` `G-DUAL-RATIO` `G-UNEVAL` `G-AUDIT` `G-AUDIT2` `G-COMPACT` |
| surfaces | `G-ARC` `G-PATC` `G-ALIAS` `G-DEDUCE` |
| learning loop | `G-LOOP` `G-QUERY` |
| decomp & basis | `G-DECOMP` `G-FGRAMMAR` `G-BASIS` |
| space & weights | `G-SPATIAL` `G-WEIGHT` `G-LINEAR` `G-LINEAR2` `G-RANKER` |
| types | `G-ADT` |
| synergy | `G-SYNERGY` `G-SYNERGY-B` |
| sockets & crypto | `G-SYM` `G-SOCK` `G-SOCK-NEG` `G-SOCK-EOF` `G-CRYPTO` `G-BEARSSL` `G-RNG` |
| LLM | `G-LLM-MOCK` `G-ASK` |
| hygiene | `G-UNIQUE` (fails if a gate name appears twice) |

### TLS suite (`verify_tls.sh`, 9 blocks)

`V0513-TLS-ON` (pinned anchor → HTTP response, prefix `HTTP/`, `BR_ERR 0`),
`V0513-HTTPS` (response lines → kernel, derivation true), `V0513-ACCEPT` (acceptance boundary),
`V0513-CONFIRM` (6 predictions), `V0513-STRIP` (markup 0→3 recovered),
`V0513-ATOMS` (stripped path == typed path atom set), `V0513-IDEM` (dedup),
`V0513-LOG` (save/load), `V0513-TLS-OFF` (no anchor → `BR_ERR_X509_NOT_TRUSTED 62`).

### Other suites

- `verify.sh` — offline experiment (`V0513-DETERMINISM`, `GRAD`, `COMPILE`, `ORACLE`, `PY`, `C1-EXT`,
  `REGIME`, `C2`, `MODEL`, `HEADROOM`, `TOKENS`, `MATCH`) + agent + lang + secrets.
- `verify_lang.sh` — `L-GROUND` (grounding gate removes unfounded counterexamples), `L-ROUNDTRIP`
  (9/9 terms round-trip through parse/render).
- `verify_secrets.sh` — `S1`–`S5`: no `sk-`-shaped literal in the tree, no provider config inside
  the tree, external config path, proxy redacts, no credential files tracked.

All gates run offline; the only network path is the manual `:ask`/`:round` demo with a real model.

---

## Layout

```
.
├── repl.sh                    English sentence REPL (Maru only)
├── verify.sh                  offline suite (experiment + agent + lang + secrets)
├── verify_agent.sh            66 agent gates (offline)
├── verify_tls.sh              TLS/HTTPS suite (9 blocks)
├── verify_lang.sh             language gates
├── verify_secrets.sh          credential gates S1–S5
├── verify_all.sh              everything + self-host fixed point (~6 min)
├── maru_dialect.md            Maru dialect syntax manual
├── data/lang/decomp_rules.l   decomposition rule library (5 records + vocab)
├── src/
│   ├── dlm/logic.l            terms, atoms, rules, facts, unification primitives
│   ├── dlm/infer.l            closure helpers, budgeted step gate
│   ├── dlm/neg.l              stratified negation closure
│   ├── dlm/proof.l            SLD proof search, proof check, certificates
│   ├── dlm/deduce.l           clause surface + deduce-query/proved contracts
│   ├── dlm/meta.l             theory transforms: memorize, lg, delete, compose
│   ├── dlm/uneval.l           (un x) generator: (eval (un x)) == x
│   ├── dlm/audit.l            proof dependency audit, strict audit
│   ├── dlm/boundary.l         boundary validation (bd-check)
│   ├── dlm/spatial.l          grid2/grid3/torus2/sparse/nbhd/layer3/matrix + choose-all/agenda
│   ├── dlm/lang/decomp.l      decomposition rule interpreter (data: data/lang/decomp_rules.l)
│   ├── dlm/lang/*.l           understanding/generation stack (deep_sem, conversion, …)
│   ├── agent/agent.l          REPL agent: kernel state, warrant, commands, LLM path
│   ├── agent/test_*.l         deterministic gate fixtures
│   ├── maru/source/arc.l      Arc surface (+ reader [...] in evaluator/reader.l)
│   ├── maru/source/patc.l     compiled pattern match
│   ├── maru/source/pattern.l  runtime pattern matcher
│   ├── maru/source/adt.l      defdata + match-data (expansion-time exhaustiveness)
│   ├── maru/source/fgrammar.l feature grammar (+ fgw.l forward declarations)
│   └── c/, *.c, measure*.py   experiment (theory revision vs backprop)
├── runtime/
│   ├── maru-socket            Maru binary with socket vm-functions
│   ├── maru-socket.ll         emitted LLVM IR
│   ├── seed/maru-seed         ordinary seed used for rebuilding
│   └── releases/              pinned Maru runtime
├── tools/
│   ├── build_maru_socket.sh   rebuild runtime/maru-socket
│   ├── selfhost_fixedpoint.sh self-host fixed point check
│   ├── llm_proxy.py           plaintext ↔ HTTPS boundary, mock mode
│   ├── make_png_llm.py        record the three-way REPL demo to a PNG
│   ├── gen_synergy_corpus.py  / measure_synergy.py   (0500 workload A)
│   └── gen_synergy2.py        / measure_synergy2.py  (0501 workload B)
├── docs/
│   ├── release-0xxx.md        per-version notes (0446 … 0512)
│   ├── prereg-history.md      all pre-registrations
│   └── demo/                  recorded demo (png, transcripts)
└── 00-prereg*.sh              pre-registration scripts (gitignored, folded into docs)
```

---

## Rebuilding the socket-enabled Maru

```bash
bash tools/build_maru_socket.sh          # writes runtime/maru-socket
bash tools/selfhost_fixedpoint.sh        # 3 generations, .ll identical, stripped binary equal
```

The build uses `runtime/seed/maru-seed`, an **ordinary seed without embedded payloads**. Using the
shipped `maru-compiler` as the seed would silently ignore source edits (it prefers its own embedded
sources).

Socket support lives in `src/maru/source/platforms/linux/streams.l` as `define-vm-function` forms
lowered to inline-asm syscalls (`linux/SYS_socket 41`, `linux/SYS_connect 42`); the binary stays
freestanding (`-nostdlib -nostartfiles -ffreestanding`).

TLS is BearSSL linked into the same image (294 sources, `-mstackrealign`), with HMAC-DRBG seeded from
Maru entropy; the trust anchor is a pinned certificate. `br_x509_minimal_set_time` days are counted
from 1 Jan year 0 AD (Un*x epoch = 719528).

---

## LLM boundary

Maru speaks plaintext TCP to a local proxy; the proxy terminates TLS and calls the HTTPS endpoint.

```bash
python3 tools/llm_proxy.py                       # reads provider config, calls the real model
LLM_MOCK=1 python3 tools/llm_proxy.py            # offline mock, used by the gate suite
LLM_MODEL=deepseek-v4.1-flash-1214 python3 tools/llm_proxy.py
LLM_EFFORT=high python3 tools/llm_proxy.py       # sends reasoning effort fields (effect unverified)
LLM_URL=... LLM_KEY=... python3 tools/llm_proxy.py
```

The proxy reads `providers[<LLM_PROVIDER>].apiKey` from the file named by `LLM_MODELS_JSON` (default
`/research/models.json`, outside the tree) or `LLM_KEY` from the environment. The key stays in memory,
is never logged, never written to a session file or the Maru socket, and every error string passes a
redactor.

---

## Design notes and pitfalls (measured)

**Maru runtime**

- `(define x ...)` is expand-time; `set` for later updates. Every `define-function` must precede its
  use — forward references and mutual recursion fail with `encode/symbol: failed for <name>`.
- `define-form` macros expand at load time; `[...]` expands in the **reader**; pattern/clause at load.
- `loop` is a built-in macro name; defining a function named `loop` crashes at load.
- `cond`/`case` support `else`; `match` is exactly `(match pat expr then else)`.
- `(for (i init limit step) body ...)` — first argument is a list (4 elements).
- Variables are compared **by value**: `(list 'var 'w)` shared across two rules collapses them into
  one variable — build fresh variable objects per rule.
- `<data>` arguments are copied into vm-functions; return values go through a stack cell
  (`sock-recv1`), one byte per call.
- `[...]` in a `match` pattern position is silently a literal list pattern (always false).
- No `try`/`catch`; `error` aborts the run.

**Kernel**

- proof search: non-ground body goals now also try rules (0491); `closure == provable` 18/18.
- `admit-rule` requires non-vacuity, no counterexample, and a `p-proof-check` certificate.
- warrant records depend on **content** keys (rule expression, fact atoms), not positions: a
  positional key was invalidated by `rebuild` (0465/0490/0493).
- `audit?` (`audit-strict`) has zero discriminating power at admission on this corpus (0493) and is
  not wired into admission.

**Measurement**

- Always compare against the same checksum and separate formatting from syntax changes.
- Word count / proxy tokens ≠ BPE tokens; a token saving claim is a *proxy* claim.
- `[(and ...)]` costs 2 tokens more than `[and ...]` — use the minimal bracket form.

---

## Boundaries

- **One fixture** for the experiment: 10 inputs, 5 units, 14 literals; measured coordinate is
  80 train / 64 test at `EPOCHS=64` (`run.sh` passes `-DNTRAIN=80 -DEPOCHS=64`).
- **Language layer covers a controlled fragment**: 5 sentence templates, closed lexicon.
- **Prohibited atom set is a fixture design value**, not learned.
- **Synergy**: surface combinations are additive in token cost; no superadditive effect measured.
- **REPL state is one process**: `:save`/`:load` round-trip the basis and sentence log; there is no
  multi-session transcript beyond that.

---

## Requirements

- Linux x86_64, `clang`, `python3` (3.10+); `ffmpeg` and `python3-pil` only for regenerating the demo.
- Maru runtime pinned in `maru.lock`.

## License

Maru is vendored under its own license; see `LICENSE.maru` and `maru.lock`.
