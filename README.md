# dlm v0.0610

A deductive-learning workbench for a logical kernel, dialogue layer, language
acquisition, cached/active web learning, native LLVM-IR analysis, and a
counterexample-guided emitter–IR causal model. Knowledge lives as facts, rules
and prohibitions; changes are certified or rejected by a small logical kernel
and can be retracted again.

The Maru Lisp runtime/compiler is an external dependency. `tools/maru_env.sh`
resolves it through `MARU_ROOT` (default `/research/maru_v0.0006`); the newer
IR/emitter gates pin their inputs to `/research/maru_v0.0016`–`/research/maru_v0.0019`.

## Latest state (v0.0610)

- **Frozen emitter-model transfer** (`dlm_v0.0610`): the four `0.0609` CEGIS
  premises (`O1 cons=NONE`, `O2 width_ok=1`,
  `O3 small=1,width_ok=0,dsttype=%word`, `O4 width_ok=1,oop_uses=2`) were
  applied without re-learning to held-out and counterfactual Maru runtime
  `.ll` files. Every match is validated by the actual rewrite oracle and by
  an independent Python oracle.
  - `maru_v0.0016` held-out: `roundtrip=359, dead_lit=2426, unknown=0`,
    `bad=0`, missed=0.
  - `maru_v0.0015` held-out: rules transfer soundly (`bad=0`, union 3980) but
    frozen producer/consumer attribution reports `unknown=3621/3980`; older
    IR patterns require per-version emitter extraction.
  - `maru_v0.0024` counterfactual: all residual classes and frozen matches are
    zero.
  - Gate: `G-TRANSFER-HELDOUT`; suite marker `V0610-AGENT-ALL-PASS`.
- **Non-circular CEGIS** (`dlm_v0.0609`): removed the feature-formula oracle;
  `cg-oracle-o1` / `cg-oracle-pair` apply the candidate rewrite to actual IR
  fragments and verify def-use, CFG dominance, type width and residual
  references. Greedy information-gain premise synthesis produced:
  `O1` coverage 2428, `O2` 114, `O3` 245, `O4` 96 (pair union 359/359,
  unsound 0). Negative control `O5_DIRECT_SUBST_NEG` retracts (`retract=1`);
  independent rewrites pass `opt -passes=verify` for O1–O4 and fail for O5.
  - Gates: `G-EMITTER-TOKENIZER`, `G-EMITTER-MODEL`, `G-EMITTER-PROV`,
    `G-EMITTER-CEGIS`.
- **Emitter–IR causal model** (`dlm_v0.0607`–`0608`): native Maru Lisp parser
  extracts 42 unique emitters / 43 forms from `emit-llvm.l`, resolves helper
  templates (`word-operand`, memory emitters), handles Maru character literals
  (`?\"` etc.), attributes residual `maru-socket.ll` pairs and dead literal
  `inttoptr` definitions, and compares against a direct `.ll`/`emit-llvm.l`
  re-parse oracle.
- **Native LLVM-IR pipeline** (`0.0593`–`0.0602`): Python-free Maru Lisp LLVM
  lexer, structured parser, native repair/improve operators, undef-repair
  counterexample/retraction loop, CFG dominance, proof graphs, and 509-function
  module rewrites verified by `opt`/`clang`/C harnesses.
- **Maru compiler validation records** (`0.0603`–`0.0606`): checks for
  `maru_v0.0016` literal alias, `maru_v0.0017` adaptive GC, retracted
  `v0.0018`/`v0.0019` probes, and the retained `v0.0019` structural gates.
- **Earlier DLM capabilities retained**: basis cells, axiom dialogue/revision,
  proof-graph store, cached/web-scale/active web learning, live baseline, and
  deductive language-rule filling (`G-DED-LANG` from `0.0568`).
- Gate count in `verify_agent.sh`: 132 unique gates (all 75 `0.0568` gates
  retained plus 57 new gates). Latest targeted gates passed; the full
  `verify_agent.sh` run (~1 hour+) is not rerun for `0.0607`–`0.0610`.

## What it does

- Reads short English sentences into kernel facts, rules, exceptions and
  prohibitions, with mechanical and deductive language layers.
- Closes Horn theories with stratified negation, answers queries, and admits
  only kernel-certified rules/prohibitions with checkable proofs.
- Tracks warrants/provenance, retracts/stales evidence, persists and replays
  sessions, and runs multi-party axiom dialogue with basis-cell transfer.
- Runs a closed web loop in REPL state: cached search, nondeterministic
  choice-stream extraction, consistency gating, provenance and surface answers;
  includes web-scale and active-novelty curricula and a live baseline probe.
- Runs language acquisition (probe/learn/self-test plus deductive multi-example
  LGG with optional literals, alternatives, negative constraints and
  counterexample retraction).
- Reads and verifies real Maru LLVM IR natively in Maru Lisp: lexer/parser,
  CFG dominance, undef/type repair theories, proof graphs, emitter causal
  model/Cegis, and held-out rule transfer.

## Quick start

Requirements: standalone Maru tree at `MARU_ROOT` (or override
`MARU_RUNTIME`/`MARU_ROOT`). For the native IR/emitter gates the expected
external trees are `/research/maru_v0.0016` … `/research/maru_v0.0019` as
referenced by `verify_agent.sh` and `tools/audit_maru*.py`.

```bash
cd /research/dlm_v0.0610

./repl.sh                 # English/:command REPL on external Maru runtime
bash verify_agent.sh      # full DLM agent/offline gate suite (long, ~1h+)
bash verify_all.sh        # agent + offline + TLS + language + secrets suites
```

For the new emitter/transfer gates specifically:

```bash
cd /research/dlm_v0.0610
export MARU_ROOT=/research/maru_v0.0019; source tools/maru_env.sh
"$MARU" $FILES src/agent/ir_emitter_model_run.l > out/ir_emitter_model_run.txt
python3 tools/compare_emitter_graph.py
"$MARU" $FILES src/agent/ir_emitter_cegis_run.l > out/ir_emitter_cegis_run.txt
python3 tools/check_emitter_cegis.py
python3 tools/check_emitter_transfer.py
```

## REPL commands

Agent commands include `:observe`, `:retract`, `:query`, `:yes`, `:no`,
`:cand`, `:warrant`, `:stale`, `:sources`, `:revise`, `:gate`, `:save`,
`:load`, `:status`, `:ask`, `:round`, `:help`, `:quit`.

Additional command groups:

- Axiom/proof: `:axiom ...` (dialogue, verdict, proof, forms, refresh),
  `:axsavegraph`, `:axloadgraph`, `:irbuild`, `:irsavegraph`, `:irloadgraph`.
- Web/curriculum: `:websearch`, `:websearch-det`, `:webask`, `:webfetch`,
  `:scaleload`, `:round`.
- Language: `:langloop`, `:langstatus`, `:langparse`, `:langsay`,
  `:langselftest`, `:dlmode`, `:dlpos`, `:dlneg`, `:dlparse`, `:dlsay`,
  `:dlstatus`.
- IR/bench: `:irbench`, `:irfullinfo`, `:irfullbench`, `:irinfo`.

## Repository layout

- `src/dlm/` — kernel and reasoning modules: `logic.l`, `proof.l`, `deduce.l`,
  `neg.l`, `meta.l`, `basis_cell.l`, `axiom_rev.l`, `spatial.l`, `packed_search.l`,
  `cond_routing.l`, web modules (`web_loop.l`, `web_active.l`, `web_scale.l`),
  and language modules under `src/dlm/lang/`.
- `src/dlm/ir_*.l` — native LLVM-IR stack: lexer/parser/renderer, proof,
  repair, undef theory/oracle/revision, roundtrip rewrites, emitter model,
  CEGIS (`ir_emitter_cegis.l`), and transfer (`ir_emitter_transfer.l`).
- `src/agent/` — dialogue/REPL drivers and benchmark runners, including
  `ir_emitter_model_run.l`, `ir_emitter_cegis_run.l`,
  `ir_emitter_transfer_run.l`, and IR/undef/result drivers.
- `tools/` — DLM utilities, independent oracles (`compare_emitter_graph.py`,
  `check_emitter_cegis.py`, `check_emitter_transfer.py`), Maru audit scripts,
  IR benchmark runners and comparison/extraction tools.
- `docs/release-0xxx.md` — release notes; `00-prereg-0xxx.sh` and
  `*.sha256` — pre-registrations; `docs/demo/` — recorded sessions.
- `channel.lst` — DLM source/channel files loaded on the external Maru runtime.

## Recorded milestones (selected)

| version | experiment | observed result |
|---|---|---|
| 0.0568 | deductive language-rule filling | mechanical 2/8, one-shot 5/8, deductive 8/8; negative retraction; gate `G-DED-LANG` |
| 0.0593–0.0594 | native Maru Lisp LLVM lexer + isolation splicer | zero Python in gate; 509 functions; gates `G-NATIVE-LLVM-LEXER`, `G-NATIVE-LL-PARSER-ISO` |
| 0.0595–0.0602 | native parser/undef/CFG/repair + roundtrip rewrite loop | 414/414 undef controls, 509/509 module rewrites, negative-control rejection |
| 0.0607–0.0608 | emitter extraction + audit repair | 42 emitters/43 forms; 21 emitters with `ptrtoint`; 0 UNKNOWN residual attribution |
| 0.0609 | non-circular CEGIS | O1 2428 / O2 114 / O3 245 / O4 96; 359/359 union; O5 retract; opt verify passes |
| 0.0610 | held-out rule transfer | `v0016` clean (`unknown=0`, `bad=0`); `v0015` `unknown=3621`, rules sound; `v0024` all zero |

## Limits

- General open-domain language understanding is not solved; language-rule
  benchmarks are deterministic fixtures with small grammars.
- `opt -passes=verify` checks IR well-formedness/SSA/types; it does not by
  itself prove behavioral equivalence of rewrites.
- The causal attribution model is tied to the emitter map of its source
  version: held-out `maru_v0.0015` has high `unknown` attribution even where
  synthesized rule premises transfer soundly.
- Full `verify_agent.sh` regression for the latest emitter/transfer versions
  has not been rerun; targeted gates and independent oracles passed.
- Web gates use cached local fixtures; live HTTPS/DNS paths require network
  and external model configuration.

## Latest release notes

- `docs/release-0610.md` — frozen emitter-model / CEGIS rule held-out transfer.
- `docs/release-0609.md` — non-circular CEGIS, label/same_block repair, retract.
- `docs/release-0608.md` — tokenizer/oracle repair + initial native CEGIS.
- `docs/release-0607.md` — native emitter-IR causal model.
- `docs/release-0595.md` … `docs/release-0606.md` — native LLVM parser,
  undef/CFG/repair/roundtrip experiments and Maru validation records.
