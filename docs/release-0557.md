# dlm 0.0557 — Maru implementation separated out; DLM focused on deductive learning

## Separation
- Moved the Maru implementation to standalone `/research/maru_v0.0001` (own repo tree,
  `tools/build_maru_socket.sh`, `tools/selfhost_fixedpoint.sh`, Maru tests `verify.sh` and
  `maru_dialect.md`).
- Removed from this DLM tree:
  - `src/maru/**` (evaluator, compiler, language modules, C shims, tools-for-build);
  - `runtime/**` (Maru seed, built `maru-socket`, `.ll`, payloads, old releases);
  - `tools/build_maru_socket.sh`, `tools/selfhost_fixedpoint.sh`,
    `tools/measure_lang_features.py`, `tools/measure_rt_form.py`, `tools/rt_form_py.py`,
    `tools/echo_server.py`;
  - `maru_dialect.md`, `maru.lock`, `LICENSE.maru`;
  - the duplicate `src/dlm/lang/conversion.l` (provided by external Maru `conversion.l`);
  - Maru-only fixtures (`test_arc`, `test_patc`, `test_bel`, `test_formeval`, `test_evolve`,
    `test_safe*`, `test_dyn`, `test_quote`, `test_fold`, `test_const_if`, `test_mutual`,
    `test_letrec`, `test_pat_*`, `test_sig_*`, `test_module*`, `test_hygienic`, `test_tailsum`,
    `test_pe*`, `test_arith_chain`, `test_adt_*`, `test_socket*`, `test_crypto`,
    `test_bearssl`, `test_rng`, `exp_lang_*`, `exp_*gap`, `exp_rt_form`);
  - Maru-only historical release docs 0521-0556 (except DLM 0526-0528 acceptance docs).
- `verify_agent.sh` now contains only DLM gates (61 gates: parse/admit/retract/persist/negation/
  guard/dialogue/proof/meta/lang-layer/synergy/linear/ranker/ADT statuses/grid/dialog/growth,
  plus `G-UNIQUE`). Removed Maru gates: socket/crypto/BearSSL/RNG, Arc/PATC, Bel,
  formeval/evolve/recover/dyn-unwind, lang-features/rt-form, quote/fold/dedup/const-if/mutual/
  no-dead-ret, adt-check/letrec-pat/sig-static/module/hygienic/tailcall/pe/arith-peep/
  adt-nested/pe-rec/adt-quote.

## External Maru interface
- `tools/maru_env.sh` sets `MARU_ROOT` (default `/research/maru_v0.0001`), `MARU_RUNTIME`
  (default `$MARU_ROOT/runtime/maru-socket`), and builds `FILES` = external Maru channel
  (`$MARU_ROOT/channel.lst`) + DLM-only `channel.lst`.
- `tools/maru_runtime.py` provides the same resolution for Python tools
  (`bench_synergy.py`, `label_via_kernel.py`, `geo_fetch.py`, `measure_match.py`,
  `measure_synergy*.py`, `src/measure.py`).
- DLM `channel.lst` now contains only DLM load order:
  `src/dlm/logic.l`, `spatial`, `axioms`, `boundary`, `infer`, `neg`,
  `data/lang/lexfeat_data.l`, `src/dlm/lang/{lexfeat,pname,langdata,deep_sem}.l`,
  `data/lang/decomp_rules.l`, `decomp`, `fgw`, `fgrammar`, `open_sem`,
  `src/dlm/{proof,deduce,meta,uneval,audit}.l`, `src/agent/agent.l`.
- `repl.sh`, `run.sh`, `verify.sh`, `verify_agent.sh`, `verify_lang.sh`, `verify_tls.sh`,
  `verify_net.sh` all use the external runtime; `verify_all.sh` drops the self-host check and
  instead prints external dependency resolution (`MARU-EXTERNAL-PASS`).

## Verification (measured on this tree with MARU_ROOT=/research/maru_v0.0001)
- `bash verify_agent.sh` -> `V0557-AGENT-ALL-PASS` (61 DLM gates)
- `bash verify.sh` -> `V0557-ALL-PASS` (offline C/Python DLM suites)
- `bash verify_lang.sh` -> `V0557-LANG-ALL-PASS`
- `bash verify_secrets.sh` -> `V0557-SECRETS-ALL-PASS`
- `bash verify_tls.sh` -> `V0557-TLS-ALL-PASS`
- `bash verify_net.sh` (needs network) -> `V0557-NET/BASIS/KERNEL PASS`
- `bash verify_all.sh` -> `V0557-ALL-SUITES-PASS`
