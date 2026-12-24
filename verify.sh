#!/usr/bin/env bash
# dlm 0.0443 verify — 인프라 게이트 + 결정성 2회. verify green ≠ 가설 지지. 판별은 out/measure.txt의 H-* 라인.
set -euo pipefail
cd "$(dirname "$0")"
source tools/maru_env.sh
bash run.sh > out/verify_a.txt 2>&1
bash run.sh > out/verify_b.txt 2>&1
diff out/verify_a.txt out/verify_b.txt > /dev/null
grep -q 'G-GRAD .*PASS' out/verify_a.txt
grep -q 'OR-PARITY PASS' out/verify_a.txt
grep -q 'G6-M1 REJECT' out/verify_a.txt
grep -q 'G6-M2 REJECT' out/verify_a.txt
grep -q 'G6-M3 REJECT' out/verify_a.txt
grep -q 'GATES-SELFTEST cases=6 fail=0' out/verify_a.txt
grep -q 'G0 20/20' out/verify_a.txt
grep -q 'G-COMPILE 20/20' out/verify_a.txt
grep -q 'G-PY 20/20' out/verify_a.txt
grep -q 'G-SIG E3!=E0 기저 상이=16/20 PASS' out/verify_a.txt
grep -q 'G-EXTRACT-PROP 40/40' out/verify_a.txt
grep -q 'H-EXTRACT' out/verify_a.txt
grep -q 'H-NETFREE' out/verify_a.txt
grep -q 'DLM0445-DONE' out/verify_a.txt
echo "V0560-DETERMINISM PASS (2회 바이트 동일)"
echo "V0560-GRAD PASS (역전파 유한차분)"
echo "V0560-COMPILE PASS (전수 1024)"
echo "V0560-ORACLE PASS (Maru 1024입력 전수 fd 재계산, 변이 3종 거부)"
echo "V0560-PY PASS (독립 Python 12기저 fd 재계산 20/20)"
python3 src/measure_ext.py > out/measure_ext.txt 2>&1
grep -q 'INDEP-PY: 40/40' out/measure_ext.txt || { echo "V0560-C1-EXT FAIL (independent recompute)"; tail -5 out/measure_ext.txt; exit 1; }
grep -q 'C1-H1 (E5-E3 >= +20): SUPPORTED' out/measure_ext.txt || { echo "V0560-C1-H1 FAIL"; tail -5 out/measure_ext.txt; exit 1; }
grep -E '^C1-H[123]' out/measure_ext.txt
echo "V0560-C1-EXT PASS (시드 160-199 40개, 독립 Python 6팔 재계산 40/40 일치)"
echo "V0560-VERDICT H-EXTRACT/H-NETFREE/H-BIMODAL은 out/measure.txt에서, C1 판정은 out/measure_ext.txt에서 재현 (verify green ≠ 가설 지지)"
bash verify_agent.sh > out/verify_agent.txt 2>&1
grep -q 'V0574-AGENT-ALL-PASS' out/verify_agent.txt
echo "V0560-AGENT PASS (소켓/파서/채택/철회/영속화/모의LLM 오프라인)"
bash verify_lang.sh > out/verify_lang.txt 2>&1
grep -q 'V0560-LANG-ALL-PASS' out/verify_lang.txt
echo "V0560-LANG PASS (grounded gate + deep_sem 5형식 왕복)"
bash verify_secrets.sh > out/verify_secrets.txt 2>&1
grep -q 'V0560-SECRETS-ALL-PASS' out/verify_secrets.txt
echo "V0560-SECRETS PASS (no credential in tree, external config, redaction)"
python3 src/regime_confirm.py 200 240 > out/regime.txt 2>&1
grep -q 'P-C1 fdnet_bp>=120: acc=0.675' out/regime.txt || { echo "V0560-REGIME FAIL (P-C1 재현)"; tail -6 out/regime.txt; exit 1; }
grep -q 'P-C2 err0: best T=15 acc=0.575' out/regime.txt || { echo "V0560-REGIME FAIL (P-C2 err0 재현)"; tail -6 out/regime.txt; exit 1; }
grep -E '^P-C[123]|^BASELINE' out/regime.txt
echo "V0560-REGIME PASS (시드 200-239 확증 재현; P-C1 기각을 그대로 출력)"
python3 src/measure_lever.py > out/measure_lever.txt 2>&1
grep -q 'PY-PARITY seed=240 E3: emit=0 python=0 OK' out/measure_lever.txt || { echo "V0560-C2 FAIL (parity)"; tail -6 out/measure_lever.txt; exit 1; }
for h in 'C2-H1 fdnet: L0=137.6; 최소 팔 L1=362.2 (-163.2% 감소) -> REJECTED' \
         'C2-H2 E3 비악화 (<= 172.2): REJECTED' 'C2-H3 무개선 국면 |T|=16, 레버로 개선된 시드 16 (1.00) -> REJECTED'; do
  grep -qF "$h" out/measure_lever.txt || { echo "V0560-C2 FAIL: $h"; tail -6 out/measure_lever.txt; exit 1; }
done
grep -E '^C2-H' out/measure_lever.txt
echo "V0560-C2 PASS (레버 4팔 재현; H1/H2/H3 전부 기각을 그대로 출력)"
python3 tools/make_corpus.py > out/corpus.txt 2>&1
python3 tools/label_via_kernel.py > out/labels.txt 2>&1
grep -q 'labeled 120/120' out/labels.txt || { echo "V0560-MODEL FAIL (라벨 수집)"; tail -3 out/labels.txt; exit 1; }
python3 src/accept_model.py > out/model.txt 2>&1
grep -q 'holdout acc = 0.667' out/model.txt || { echo "V0560-MODEL FAIL (P1 수치 재현)"; tail -6 out/model.txt; exit 1; }
grep -q 'P1 acc>=0.85: REJECTED' out/model.txt || { echo "V0560-MODEL FAIL (P1 판정)"; tail -6 out/model.txt; exit 1; }
grep -q 'P3 ablation drop>=0.10: REJECTED' out/model.txt || { echo "V0560-MODEL FAIL (P3 판정)"; tail -6 out/model.txt; exit 1; }
grep -E 'holdout acc|ablation|P[123] |탐색' out/model.txt
echo "V0560-MODEL PASS (표면 특징 예측 재현: P1 0.667 기각, P3 기각, 층화 탐색 0.500 < 0.667)"
python3 tools/gen_search_probe.py > out/gen_probe.txt 2>&1
$MARU $FILES out/search_probe.l > out/search_probe.out 2>&1 || true
python3 src/search_headroom.py > out/headroom.txt 2>&1
grep -q 'P1 순서민감(max/min>=1.5) 6/6' out/headroom.txt || { echo "V0560-HEADROOM FAIL (P1)"; cat out/headroom.txt; exit 1; }
grep -q 'P2 절감여지(>=25%) 6/6' out/headroom.txt || { echo "V0560-HEADROOM FAIL (P2)"; cat out/headroom.txt; exit 1; }
grep -q 'P3 깊이상관(통합>0.5) -> REJECTED' out/headroom.txt || { echo "V0560-HEADROOM FAIL (P3 재현)"; cat out/headroom.txt; exit 1; }
grep -E 'P1 |P2 |P3 |깊이 상관' out/headroom.txt
echo "V0560-HEADROOM PASS (순서 민감 6/6, 절감여지 6/6 최대 101x, 깊이상관은 순서별 +/- 로 통합 기각)"
python3 tools/gen_code_corpus.py > out/gen_code.txt 2>&1
$MARU $FILES out/code_eval.l > out/code_eval.out 2>&1 || true
python3 tools/measure_tokens.py > out/tokens.txt 2>&1
grep -q 'P1 chars<=-20%: SUPPORTED' out/tokens.txt || { echo "V0560-TOKENS FAIL (P1)"; cat out/tokens.txt; exit 1; }
grep -q 'P2 tokens<=-15%: SUPPORTED' out/tokens.txt || { echo "V0560-TOKENS FAIL (P2)"; cat out/tokens.txt; exit 1; }
grep -q 'P3 semantic equality: SUPPORTED' out/tokens.txt || { echo "V0560-TOKENS FAIL (P3)"; cat out/tokens.txt; exit 1; }
grep -E 'chars std|tokens\(std\)|semantic|P[123] ' out/tokens.txt
echo "V0560-TOKENS PASS (생성 코드 22쌍: 문자 -35.6%, 토큰 프록시 -35.1%, 의미 동등 22/22)"
REPS=1 python3 tools/measure_match.py > out/match.txt 2>&1
grep -q 'M1 동치(체크섬 동일)          : SUPPORTED (111120000)' out/match.txt || { echo "V0560-MATCH FAIL (동치)"; cat out/match.txt; exit 1; }
grep -q 'chars A=606 C=506' out/match.txt || { echo "V0560-MATCH FAIL (문자수 재현)"; cat out/match.txt; exit 1; }
grep -q "M2' 시간 -10% 이상            : SUPPORTED" out/match.txt || { echo "V0560-MATCH FAIL (M2' 시간)"; cat out/match.txt; exit 1; }
grep -q "M3' 문자 악화 없음             : SUPPORTED" out/match.txt || { echo "V0560-MATCH FAIL (M3' 문자)"; cat out/match.txt; exit 1; }
grep -q "ADOPT C (0481 기준: M1&M2'&M3'): YES" out/match.txt || { echo "V0560-MATCH FAIL (채택 판정)"; cat out/match.txt; exit 1; }
grep -E 'arm [ABC]|chars A|time |M2.|M3.|ADOPT' out/match.txt
echo "V0560-MATCH PASS (4함수 적용: 문자 -16.5%, 시간 -38%, 해석 0스텝, 동치 — 0481 기준 채택)"
echo "V0560-ALL-PASS"

python3 tools/verify_runtime_rebase_0621.py > "$OUT/runtime_rebase_0621_verify.txt" 2>&1 || { echo "G-MARU-RUNTIME-REBASE FAIL"; cat "$OUT/runtime_rebase_0621_verify.txt"; exit 1; }
grep -qF "G-MARU-RUNTIME-REBASE PASS" "$OUT/runtime_rebase_0621_verify.txt" || { echo "G-MARU-RUNTIME-REBASE FAIL (gate)"; cat "$OUT/runtime_rebase_0621_verify.txt"; exit 1; }
echo "G-MARU-RUNTIME-REBASE PASS"
echo "V0621-AGENT-ALL-PASS"

python3 tools/run_maru_struct_learn_bench.py > "$OUT/maru_struct_learn_verify.txt" 2>&1 || { echo "G-MARU-STRUCT-LEARN FAIL"; cat "$OUT/maru_struct_learn_verify.txt"; exit 1; }
grep -qF "G-MARU-STRUCT-LEARN PASS" "$OUT/maru_struct_learn_verify.txt" || { echo "G-MARU-STRUCT-LEARN FAIL (gate)"; cat "$OUT/maru_struct_learn_verify.txt"; exit 1; }
echo "G-MARU-STRUCT-LEARN PASS"
echo "V0622-AGENT-ALL-PASS"

python3 tools/run_maru_eval_learn_bench.py > "$OUT/maru_eval_learn_verify.txt" 2>&1 || { echo "G-MARU-EVAL-LEARN FAIL"; cat "$OUT/maru_eval_learn_verify.txt"; exit 1; }
grep -qF "G-MARU-EVAL-LEARN PASS" "$OUT/maru_eval_learn_verify.txt" || { echo "G-MARU-EVAL-LEARN FAIL (gate)"; cat "$OUT/maru_eval_learn_verify.txt"; exit 1; }
echo "G-MARU-EVAL-LEARN PASS"
echo "V0623-AGENT-ALL-PASS"

python3 tools/run_maru_diag_learn_bench.py > "$OUT/maru_diag_learn_verify.txt" 2>&1 || { echo "G-MARU-DIAG-LEARN FAIL"; cat "$OUT/maru_diag_learn_verify.txt"; exit 1; }
grep -qF "G-MARU-DIAG-LEARN PASS" "$OUT/maru_diag_learn_verify.txt" || { echo "G-MARU-DIAG-LEARN FAIL (gate)"; cat "$OUT/maru_diag_learn_verify.txt"; exit 1; }
echo "G-MARU-DIAG-LEARN PASS"
echo "V0624-AGENT-ALL-PASS"

python3 tools/run_diag_neurosym_prefilter_bench.py > "$OUT/diag_neurosym_prefilter_verify.txt" 2>&1 || { echo "G-DLM-DIAG-PREFILTER FAIL"; cat "$OUT/diag_neurosym_prefilter_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-PREFILTER PASS" "$OUT/diag_neurosym_prefilter_verify.txt" || { echo "G-DLM-DIAG-PREFILTER FAIL (gate)"; cat "$OUT/diag_neurosym_prefilter_verify.txt"; exit 1; }
echo "G-DLM-DIAG-PREFILTER PASS"
echo "V0625-AGENT-ALL-PASS"

python3 tools/verify_diag_abstain_0626.py > "$OUT/diag_abstain_0626_verify.txt" 2>&1 || { echo "G-DLM-DIAG-ABSTAIN FAIL"; cat "$OUT/diag_abstain_0626_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-ABSTAIN PASS" "$OUT/diag_abstain_0626_verify.txt" || { echo "G-DLM-DIAG-ABSTAIN FAIL (gate)"; cat "$OUT/diag_abstain_0626_verify.txt"; exit 1; }
echo "G-DLM-DIAG-ABSTAIN PASS"
echo "V0626-AGENT-ALL-PASS"

python3 tools/run_diag_guide_gen_bench.py > "$OUT/diag_guide_gen_verify.txt" 2>&1 || { echo "G-DLM-DIAG-GUIDE-GEN FAIL"; cat "$OUT/diag_guide_gen_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-GUIDE-GEN PASS" "$OUT/diag_guide_gen_verify.txt" || { echo "G-DLM-DIAG-GUIDE-GEN FAIL (gate)"; cat "$OUT/diag_guide_gen_verify.txt"; exit 1; }
echo "G-DLM-DIAG-GUIDE-GEN PASS"
echo "V0627-AGENT-ALL-PASS"

python3 tools/run_diag_repair_bench.py > "$OUT/diag_repair_verify.txt" 2>&1 || { echo "G-DLM-DIAG-GUIDE-REPAIR FAIL"; cat "$OUT/diag_repair_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-GUIDE-REPAIR PASS" "$OUT/diag_repair_verify.txt" || { echo "G-DLM-DIAG-GUIDE-REPAIR FAIL (gate)"; cat "$OUT/diag_repair_verify.txt"; exit 1; }
echo "G-DLM-DIAG-GUIDE-REPAIR PASS"
echo "V0628-AGENT-ALL-PASS"

python3 tools/run_diag_feedback_bench.py > "$OUT/diag_feedback_verify.txt" 2>&1 || { echo "G-DLM-DIAG-ORACLE-FEEDBACK FAIL"; cat "$OUT/diag_feedback_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-ORACLE-FEEDBACK PASS" "$OUT/diag_feedback_verify.txt" || { echo "G-DLM-DIAG-ORACLE-FEEDBACK FAIL (gate)"; cat "$OUT/diag_feedback_verify.txt"; exit 1; }
echo "G-DLM-DIAG-ORACLE-FEEDBACK PASS"
echo "V0629-AGENT-ALL-PASS"

python3 tools/run_diag_recalibrate_suite.py > "$OUT/diag_recalibrate_verify.txt" 2>&1 || { echo "G-DLM-DIAG-RECALIBRATE FAIL"; cat "$OUT/diag_recalibrate_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-RECALIBRATE PASS" "$OUT/diag_recalibrate_verify.txt" || { echo "G-DLM-DIAG-RECALIBRATE FAIL (gate)"; cat "$OUT/diag_recalibrate_verify.txt"; exit 1; }
echo "G-DLM-DIAG-RECALIBRATE PASS"
echo "V0631-AGENT-ALL-PASS"

python3 tools/run_diag_risk_gated_auto.py > "$OUT/diag_riskgate_verify.txt" 2>&1 || { echo "G-DLM-DIAG-RISKGATE FAIL"; cat "$OUT/diag_riskgate_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-RISKGATE PASS" "$OUT/diag_riskgate_verify.txt" || { echo "G-DLM-DIAG-RISKGATE FAIL (gate)"; cat "$OUT/diag_riskgate_verify.txt"; exit 1; }
echo "G-DLM-DIAG-RISKGATE PASS"
echo "V0632-AGENT-ALL-PASS"

python3 tools/run_diag_riskgate_blind.py > "$OUT/diag_riskgate_blind_verify.txt" 2>&1 || { echo "G-DLM-DIAG-RISKGATE-BLIND FAIL"; cat "$OUT/diag_riskgate_blind_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-RISKGATE-BLIND PASS" "$OUT/diag_riskgate_blind_verify.txt" || { echo "G-DLM-DIAG-RISKGATE-BLIND FAIL (gate)"; cat "$OUT/diag_riskgate_blind_verify.txt"; exit 1; }
echo "G-DLM-DIAG-RISKGATE-BLIND PASS"
echo "V0633-AGENT-ALL-PASS"

python3 tools/run_diag_arity_risk.py > "$OUT/diag_arity_risk_verify.txt" 2>&1 || { echo "G-DLM-DIAG-ARITY-RISK FAIL"; cat "$OUT/diag_arity_risk_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-ARITY-RISK PASS" "$OUT/diag_arity_risk_verify.txt" || { echo "G-DLM-DIAG-ARITY-RISK FAIL (gate)"; cat "$OUT/diag_arity_risk_verify.txt"; exit 1; }
echo "G-DLM-DIAG-ARITY-RISK PASS"
echo "V0634-AGENT-ALL-PASS"

python3 tools/run_diag_render_normalize.py > "$OUT/diag_render_norm_verify.txt" 2>&1 || { echo "G-DLM-DIAG-RENDER-NORM FAIL"; cat "$OUT/diag_render_norm_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-RENDER-NORM PASS" "$OUT/diag_render_norm_verify.txt" || { echo "G-DLM-DIAG-RENDER-NORM FAIL (gate)"; cat "$OUT/diag_render_norm_verify.txt"; exit 1; }
echo "G-DLM-DIAG-RENDER-NORM PASS"
echo "V0635-AGENT-ALL-PASS"

python3 tools/run_diag_feedback_repair.py > "$OUT/diag_feedback_repair_verify.txt" 2>&1 || { echo "G-DLM-DIAG-FEEDBACK-REPAIR FAIL"; cat "$OUT/diag_feedback_repair_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-FEEDBACK-REPAIR PASS" "$OUT/diag_feedback_repair_verify.txt" || { echo "G-DLM-DIAG-FEEDBACK-REPAIR FAIL (gate)"; cat "$OUT/diag_feedback_repair_verify.txt"; exit 1; }
echo "G-DLM-DIAG-FEEDBACK-REPAIR PASS"
echo "V0636-AGENT-ALL-PASS"

python3 tools/run_diag_exact_memory.py > "$OUT/diag_exact_memory_verify.txt" 2>&1 || { echo "G-DLM-DIAG-EXACT-MEMORY FAIL"; cat "$OUT/diag_exact_memory_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-EXACT-MEMORY PASS" "$OUT/diag_exact_memory_verify.txt" || { echo "G-DLM-DIAG-EXACT-MEMORY FAIL (gate)"; cat "$OUT/diag_exact_memory_verify.txt"; exit 1; }
echo "G-DLM-DIAG-EXACT-MEMORY PASS"
echo "V0637-AGENT-ALL-PASS"

python3 tools/run_diag_const_nil.py > "$OUT/diag_const_nil_verify.txt" 2>&1 || { echo "G-DLM-DIAG-CONST-NIL FAIL"; cat "$OUT/diag_const_nil_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-CONST-NIL PASS" "$OUT/diag_const_nil_verify.txt" || { echo "G-DLM-DIAG-CONST-NIL FAIL (gate)"; cat "$OUT/diag_const_nil_verify.txt"; exit 1; }
echo "G-DLM-DIAG-CONST-NIL PASS"
echo "V0638-AGENT-ALL-PASS"

python3 tools/run_diag_cost_leakage_audit.py > "$OUT/diag_cost_leakage_verify.txt" 2>&1 || { echo "G-DLM-DIAG-COST-LEAKAGE FAIL"; cat "$OUT/diag_cost_leakage_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-COST-LEAKAGE PASS" "$OUT/diag_cost_leakage_verify.txt" || { echo "G-DLM-DIAG-COST-LEAKAGE FAIL (gate)"; cat "$OUT/diag_cost_leakage_verify.txt"; exit 1; }
echo "G-DLM-DIAG-COST-LEAKAGE PASS"
echo "V0639-AGENT-ALL-PASS"

python3 tools/run_diag_lto_audit.py > "$OUT/diag_lto_verify.txt" 2>&1 || { echo "G-DLM-DIAG-LTO FAIL"; cat "$OUT/diag_lto_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-LTO PASS" "$OUT/diag_lto_verify.txt" || { echo "G-DLM-DIAG-LTO FAIL (gate)"; cat "$OUT/diag_lto_verify.txt"; exit 1; }
echo "G-DLM-DIAG-LTO PASS"
echo "V0640-AGENT-ALL-PASS"

python3 tools/run_diag_stress_grid_audit.py > "$OUT/diag_stress_grid_verify.txt" 2>&1 || { echo "G-DLM-DIAG-STRESS-GRID FAIL"; cat "$OUT/diag_stress_grid_verify.txt"; exit 1; }
grep -qF "G-DLM-DIAG-STRESS-GRID PASS" "$OUT/diag_stress_grid_verify.txt" || { echo "G-DLM-DIAG-STRESS-GRID FAIL (gate)"; cat "$OUT/diag_stress_grid_verify.txt"; exit 1; }
echo "G-DLM-DIAG-STRESS-GRID PASS"
echo "V0641-AGENT-ALL-PASS"

python3 tools/run_meow_repl_bench.py > "$OUT/meow_repl_deduce_verify.txt" 2>&1 || { echo "G-DLM-REPL-MEOW-DEDUCE FAIL"; cat "$OUT/meow_repl_deduce_verify.txt"; exit 1; }
grep -qF "G-DLM-REPL-MEOW-DEDUCE PASS" "$OUT/meow_repl_deduce_verify.txt" || { echo "G-DLM-REPL-MEOW-DEDUCE FAIL (gate)"; cat "$OUT/meow_repl_deduce_verify.txt"; exit 1; }
echo "G-DLM-REPL-MEOW-DEDUCE PASS"
echo "V0643-AGENT-ALL-PASS"

python3 tools/run_meow_headtohead.py > "$OUT/meow_headtohead_verify.txt" 2>&1 || { echo "G-DLM-MEOW-HEADTOHEAD FAIL"; cat "$OUT/meow_headtohead_verify.txt"; exit 1; }
grep -qF "G-DLM-MEOW-HEADTOHEAD PASS" "$OUT/meow_headtohead_verify.txt" || { echo "G-DLM-MEOW-HEADTOHEAD FAIL (gate)"; cat "$OUT/meow_headtohead_verify.txt"; exit 1; }
echo "G-DLM-MEOW-HEADTOHEAD PASS"
echo "V0644-AGENT-ALL-PASS"

python3 tools/run_dual_repl_bench.py > "$OUT/dual_repl_bridge_verify.txt" 2>&1 || { echo "G-DLM-DUAL-REPL-BRIDGE FAIL"; cat "$OUT/dual_repl_bridge_verify.txt"; exit 1; }
grep -qF "G-DLM-DUAL-REPL-BRIDGE PASS" "$OUT/dual_repl_bridge_verify.txt" || { echo "G-DLM-DUAL-REPL-BRIDGE FAIL (gate)"; cat "$OUT/dual_repl_bridge_verify.txt"; exit 1; }
echo "G-DLM-DUAL-REPL-BRIDGE PASS"
echo "V0645-AGENT-ALL-PASS"

python3 tools/run_dual_persist_bench.py > "$OUT/dual_persist_verify.txt" 2>&1 || { echo "G-DLM-DUAL-PERSIST FAIL"; cat "$OUT/dual_persist_verify.txt"; exit 1; }
grep -qF "G-DLM-DUAL-PERSIST PASS" "$OUT/dual_persist_verify.txt" || { echo "G-DLM-DUAL-PERSIST FAIL (gate)"; cat "$OUT/dual_persist_verify.txt"; exit 1; }
echo "G-DLM-DUAL-PERSIST PASS"
echo "V0646-AGENT-ALL-PASS"

python3 tools/run_webcycle_bench.py > "$OUT/webcycle_verify.txt" 2>&1 || { echo "G-DLM-WEBCYCLE FAIL"; cat "$OUT/webcycle_verify.txt"; exit 1; }
grep -qF "G-DLM-WEBCYCLE PASS" "$OUT/webcycle_verify.txt" || { echo "G-DLM-WEBCYCLE FAIL (gate)"; cat "$OUT/webcycle_verify.txt"; exit 1; }
echo "G-DLM-WEBCYCLE PASS"
echo "V0647-AGENT-ALL-PASS"

python3 tools/run_web_talk_bench.py > "$OUT/webtalk_verify.txt" 2>&1 || { echo "G-DLM-WEBTALK FAIL"; cat "$OUT/webtalk_verify.txt"; exit 1; }
grep -qF "G-DLM-WEBTALK PASS" "$OUT/webtalk_verify.txt" || { echo "G-DLM-WEBTALK FAIL (gate)"; cat "$OUT/webtalk_verify.txt"; exit 1; }
echo "G-DLM-WEBTALK PASS"
echo "V0648-AGENT-ALL-PASS"

python3 tools/run_template_synth_bench.py > "$OUT/template_synth_verify.txt" 2>&1 || { echo "G-DLM-TEMPLATE-SYNTH FAIL"; cat "$OUT/template_synth_verify.txt"; exit 1; }
grep -qF "G-DLM-TEMPLATE-SYNTH PASS" "$OUT/template_synth_verify.txt" || { echo "G-DLM-TEMPLATE-SYNTH FAIL (gate)"; cat "$OUT/template_synth_verify.txt"; exit 1; }
echo "G-DLM-TEMPLATE-SYNTH PASS"
echo "V0649-AGENT-ALL-PASS"

python3 tools/run_numword_template_bench.py > "$OUT/numword_template_verify.txt" 2>&1 || { echo "G-DLM-NUMWORD-TEMPLATE FAIL"; cat "$OUT/numword_template_verify.txt"; exit 1; }
grep -qF "G-DLM-NUMWORD-TEMPLATE PASS" "$OUT/numword_template_verify.txt" || { echo "G-DLM-NUMWORD-TEMPLATE FAIL (gate)"; cat "$OUT/numword_template_verify.txt"; exit 1; }
echo "G-DLM-NUMWORD-TEMPLATE PASS"
echo "V0650-AGENT-ALL-PASS"

python3 tools/run_multislot_template_bench.py > "$OUT/multislot_template_verify.txt" 2>&1 || { echo "G-DLM-MULTISLOT-TEMPLATE FAIL"; cat "$OUT/multislot_template_verify.txt"; exit 1; }
grep -qF "G-DLM-MULTISLOT-TEMPLATE PASS" "$OUT/multislot_template_verify.txt" || { echo "G-DLM-MULTISLOT-TEMPLATE FAIL (gate)"; cat "$OUT/multislot_template_verify.txt"; exit 1; }
echo "G-DLM-MULTISLOT-TEMPLATE PASS"
echo "V0651-AGENT-ALL-PASS"

python3 tools/run_code_talk_bench.py > "$OUT/code_talk_verify.txt" 2>&1 || { echo "G-DLM-CODE-TALK FAIL"; cat "$OUT/code_talk_verify.txt"; exit 1; }
grep -qF "G-DLM-CODE-TALK PASS" "$OUT/code_talk_verify.txt" || { echo "G-DLM-CODE-TALK FAIL (gate)"; cat "$OUT/code_talk_verify.txt"; exit 1; }
echo "G-DLM-CODE-TALK PASS"
echo "V0652-AGENT-ALL-PASS"

python3 tools/run_code_edit_bench.py > "$OUT/code_edit_verify.txt" 2>&1 || { echo "G-DLM-CODE-EDIT FAIL"; cat "$OUT/code_edit_verify.txt"; exit 1; }
grep -qF "G-DLM-CODE-EDIT PASS" "$OUT/code_edit_verify.txt" || { echo "G-DLM-CODE-EDIT FAIL (gate)"; cat "$OUT/code_edit_verify.txt"; exit 1; }
echo "G-DLM-CODE-EDIT PASS"
echo "V0653-AGENT-ALL-PASS"

python3 tools/run_inrepl_eval_bench.py > "$OUT/inrepl_eval_verify.txt" 2>&1 || { echo "G-DLM-INREPL-EVAL FAIL"; cat "$OUT/inrepl_eval_verify.txt"; exit 1; }
grep -qF "G-DLM-INREPL-EVAL PASS" "$OUT/inrepl_eval_verify.txt" || { echo "G-DLM-INREPL-EVAL FAIL (gate)"; cat "$OUT/inrepl_eval_verify.txt"; exit 1; }
echo "G-DLM-INREPL-EVAL PASS"
echo "V0654-AGENT-ALL-PASS"

python3 tools/run_eval_rec_let_bench.py > "$OUT/eval_rec_let_verify.txt" 2>&1 || { echo "G-DLM-EVAL-REC-LET FAIL"; cat "$OUT/eval_rec_let_verify.txt"; exit 1; }
grep -qF "G-DLM-EVAL-REC-LET PASS" "$OUT/eval_rec_let_verify.txt" || { echo "G-DLM-EVAL-REC-LET FAIL (gate)"; cat "$OUT/eval_rec_let_verify.txt"; exit 1; }
echo "G-DLM-EVAL-REC-LET PASS"
echo "V0655-AGENT-ALL-PASS"

python3 tools/run_talk_eval_bench.py > "$OUT/talk_eval_verify.txt" 2>&1 || { echo "G-DLM-TALK-EVAL FAIL"; cat "$OUT/talk_eval_verify.txt"; exit 1; }
grep -qF "G-DLM-TALK-EVAL PASS" "$OUT/talk_eval_verify.txt" || { echo "G-DLM-TALK-EVAL FAIL (gate)"; cat "$OUT/talk_eval_verify.txt"; exit 1; }
echo "G-DLM-TALK-EVAL PASS"
echo "V0656-AGENT-ALL-PASS"

python3 tools/run_web_coref_bench.py > "$OUT/web_coref_verify.txt" 2>&1 || { echo "G-DLM-WEB-COREF FAIL"; cat "$OUT/web_coref_verify.txt"; exit 1; }
grep -qF "G-DLM-WEB-COREF PASS" "$OUT/web_coref_verify.txt" || { echo "G-DLM-WEB-COREF FAIL (gate)"; cat "$OUT/web_coref_verify.txt"; exit 1; }
echo "G-DLM-WEB-COREF PASS"
echo "V0657-AGENT-ALL-PASS"

python3 tools/run_code_task_pipeline_bench.py > "$OUT/code_task_pipeline_verify.txt" 2>&1 || { echo "G-DLM-CODE-TASK-PIPE FAIL"; cat "$OUT/code_task_pipeline_verify.txt"; exit 1; }
grep -qF "G-DLM-CODE-TASK-PIPE PASS" "$OUT/code_task_pipeline_verify.txt" || { echo "G-DLM-CODE-TASK-PIPE FAIL (gate)"; cat "$OUT/code_task_pipeline_verify.txt"; exit 1; }
echo "G-DLM-CODE-TASK-PIPE PASS"
echo "V0658-AGENT-ALL-PASS"

python3 tools/run_eval_logic_bench.py > "$OUT/eval_logic_verify.txt" 2>&1 || { echo "G-DLM-EVAL-LOGIC FAIL"; cat "$OUT/eval_logic_verify.txt"; exit 1; }
grep -qF "G-DLM-EVAL-LOGIC PASS" "$OUT/eval_logic_verify.txt" || { echo "G-DLM-EVAL-LOGIC FAIL (gate)"; cat "$OUT/eval_logic_verify.txt"; exit 1; }
echo "G-DLM-EVAL-LOGIC PASS"
echo "V0659-AGENT-ALL-PASS"

python3 tools/run_session_memory_bench.py > "$OUT/session_memory_verify.txt" 2>&1 || { echo "G-DLM-SESSION-MEMORY FAIL"; cat "$OUT/session_memory_verify.txt"; exit 1; }
grep -qF "G-DLM-SESSION-MEMORY PASS" "$OUT/session_memory_verify.txt" || { echo "G-DLM-SESSION-MEMORY FAIL (gate)"; cat "$OUT/session_memory_verify.txt"; exit 1; }
echo "G-DLM-SESSION-MEMORY PASS"
echo "V0660-AGENT-ALL-PASS"

python3 tools/run_multi_response_bench.py > "$OUT/multi_response_verify.txt" 2>&1 || { echo "G-DLM-MULTI-RESPONSE FAIL"; cat "$OUT/multi_response_verify.txt"; exit 1; }
grep -qF "G-DLM-MULTI-RESPONSE PASS" "$OUT/multi_response_verify.txt" || { echo "G-DLM-MULTI-RESPONSE FAIL (gate)"; cat "$OUT/multi_response_verify.txt"; exit 1; }
echo "G-DLM-MULTI-RESPONSE PASS"
echo "V0661-AGENT-ALL-PASS"

python3 tools/run_proof_integral_bench.py > "$OUT/proof_integral_verify.txt" 2>&1 || { echo "G-DLM-PROOF-INTEGRAL FAIL"; cat "$OUT/proof_integral_verify.txt"; exit 1; }
grep -qF "G-DLM-PROOF-INTEGRAL PASS" "$OUT/proof_integral_verify.txt" || { echo "G-DLM-PROOF-INTEGRAL FAIL (gate)"; cat "$OUT/proof_integral_verify.txt"; exit 1; }
echo "G-DLM-PROOF-INTEGRAL PASS"
echo "V0662-AGENT-ALL-PASS"

python3 tools/run_meow_proof_integral_bench.py > "$OUT/meow_proof_integral_verify.txt" 2>&1 || { echo "G-DLM-MEOW-PROOF-INTEGRAL FAIL"; cat "$OUT/meow_proof_integral_verify.txt"; exit 1; }
grep -qF "G-DLM-MEOW-PROOF-INTEGRAL PASS" "$OUT/meow_proof_integral_verify.txt" || { echo "G-DLM-MEOW-PROOF-INTEGRAL FAIL (gate)"; cat "$OUT/meow_proof_integral_verify.txt"; exit 1; }
echo "G-DLM-MEOW-PROOF-INTEGRAL PASS"
echo "V0663-AGENT-ALL-PASS"

python3 tools/run_meow_sentence_proof_bench.py > "$OUT/meow_sentence_proof_verify.txt" 2>&1 || { echo "G-DLM-MEOW-SENTENCE-INTEGRAL FAIL"; cat "$OUT/meow_sentence_proof_verify.txt"; exit 1; }
grep -qF "G-DLM-MEOW-SENTENCE-INTEGRAL PASS" "$OUT/meow_sentence_proof_verify.txt" || { echo "G-DLM-MEOW-SENTENCE-INTEGRAL FAIL (gate)"; cat "$OUT/meow_sentence_proof_verify.txt"; exit 1; }
echo "G-DLM-MEOW-SENTENCE-INTEGRAL PASS"
echo "V0664-AGENT-ALL-PASS"

python3 tools/run_proof_integral_fo_bench.py > "$OUT/proof_integral_fo_verify.txt" 2>&1 || { echo "G-DLM-PROOF-INTEGRAL-FO FAIL"; cat "$OUT/proof_integral_fo_verify.txt"; exit 1; }
grep -qF "G-DLM-PROOF-INTEGRAL-FO PASS" "$OUT/proof_integral_fo_verify.txt" || { echo "G-DLM-PROOF-INTEGRAL-FO FAIL (gate)"; cat "$OUT/proof_integral_fo_verify.txt"; exit 1; }
echo "G-DLM-PROOF-INTEGRAL-FO PASS"
echo "V0665-AGENT-ALL-PASS"

python3 tools/run_proof_integral_closure_bench.py > "$OUT/proof_integral_closure_verify.txt" 2>&1 || { echo "G-DLM-PROOF-INTEGRAL-EXISTENTIAL FAIL"; cat "$OUT/proof_integral_closure_verify.txt"; exit 1; }
grep -qF "G-DLM-PROOF-INTEGRAL-EXISTENTIAL PASS" "$OUT/proof_integral_closure_verify.txt" || { echo "G-DLM-PROOF-INTEGRAL-EXISTENTIAL FAIL (gate)"; cat "$OUT/proof_integral_closure_verify.txt"; exit 1; }
echo "G-DLM-PROOF-INTEGRAL-EXISTENTIAL PASS"
echo "V0666-AGENT-ALL-PASS"

python3 tools/run_meow_rank_bench.py > "$OUT/meow_rank_verify.txt" 2>&1 || { echo "G-DLM-MEOW-PROOF-RANK FAIL"; cat "$OUT/meow_rank_verify.txt"; exit 1; }
grep -qF "G-DLM-MEOW-PROOF-RANK PASS" "$OUT/meow_rank_verify.txt" || { echo "G-DLM-MEOW-PROOF-RANK FAIL (gate)"; cat "$OUT/meow_rank_verify.txt"; exit 1; }
echo "G-DLM-MEOW-PROOF-RANK PASS"
echo "V0667-AGENT-ALL-PASS"

python3 tools/run_meow_repair_bench.py > "$OUT/meow_repair_verify.txt" 2>&1 || { echo "G-DLM-MEOW-PROOF-REPAIR FAIL"; cat "$OUT/meow_repair_verify.txt"; exit 1; }
grep -qF "G-DLM-MEOW-PROOF-REPAIR PASS" "$OUT/meow_repair_verify.txt" || { echo "G-DLM-MEOW-PROOF-REPAIR FAIL (gate)"; cat "$OUT/meow_repair_verify.txt"; exit 1; }
echo "G-DLM-MEOW-PROOF-REPAIR PASS"
echo "V0668-AGENT-ALL-PASS"

python3 tools/run_verified_web_axioms_bench.py > "$OUT/verified_web_axioms_verify.txt" 2>&1 || { echo "G-DLM-VERIFIED-WEB-AXIOMS FAIL"; cat "$OUT/verified_web_axioms_verify.txt"; exit 1; }
grep -qF "G-DLM-VERIFIED-WEB-AXIOMS PASS" "$OUT/verified_web_axioms_verify.txt" || { echo "G-DLM-VERIFIED-WEB-AXIOMS FAIL (gate)"; cat "$OUT/verified_web_axioms_verify.txt"; exit 1; }
echo "G-DLM-VERIFIED-WEB-AXIOMS PASS"
echo "V0669-AGENT-ALL-PASS"

python3 tools/run_verified_credit_bench.py > "$OUT/verified_credit_verify.txt" 2>&1 || { echo "G-DLM-VERIFIED-WEB-CREDIT FAIL"; cat "$OUT/verified_credit_verify.txt"; exit 1; }
grep -qF "G-DLM-VERIFIED-WEB-CREDIT PASS" "$OUT/verified_credit_verify.txt" || { echo "G-DLM-VERIFIED-WEB-CREDIT FAIL (gate)"; cat "$OUT/verified_credit_verify.txt"; exit 1; }
echo "G-DLM-VERIFIED-WEB-CREDIT PASS"
echo "V0670-AGENT-ALL-PASS"

python3 tools/run_verified_addition_bench.py > "$OUT/verified_addition_verify.txt" 2>&1 || { echo "G-DLM-VERIFIED-ADDITION-AXIOMS FAIL"; cat "$OUT/verified_addition_verify.txt"; exit 1; }
grep -qF "G-DLM-VERIFIED-ADDITION-AXIOMS PASS" "$OUT/verified_addition_verify.txt" || { echo "G-DLM-VERIFIED-ADDITION-AXIOMS FAIL (gate)"; cat "$OUT/verified_addition_verify.txt"; exit 1; }
echo "G-DLM-VERIFIED-ADDITION-AXIOMS PASS"
echo "V0671-AGENT-ALL-PASS"

python3 tools/run_veir_core_bench.py > "$OUT/veir_core_verify.txt" 2>&1 || { echo "G-DLM-VEIR-IR-CORE FAIL"; cat "$OUT/veir_core_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-IR-CORE PASS" "$OUT/veir_core_verify.txt" || { echo "G-DLM-VEIR-IR-CORE FAIL (gate)"; cat "$OUT/veir_core_verify.txt"; exit 1; }
echo "G-DLM-VEIR-IR-CORE PASS"
echo "V0672-AGENT-ALL-PASS"

python3 tools/run_veir_cert_bench.py > "$OUT/veir_cert_verify.txt" 2>&1 || { echo "G-DLM-VEIR-CERTIFIED-FOLD FAIL"; cat "$OUT/veir_cert_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-CERTIFIED-FOLD PASS" "$OUT/veir_cert_verify.txt" || { echo "G-DLM-VEIR-CERTIFIED-FOLD FAIL (gate)"; cat "$OUT/veir_cert_verify.txt"; exit 1; }
echo "G-DLM-VEIR-CERTIFIED-FOLD PASS"
echo "V0673-AGENT-ALL-PASS"

python3 tools/run_veir_blockargs_bench.py > "$OUT/veir_blockargs_verify.txt" 2>&1 || { echo "G-DLM-VEIR-BLOCK-ARGS FAIL"; cat "$OUT/veir_blockargs_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-BLOCK-ARGS PASS" "$OUT/veir_blockargs_verify.txt" || { echo "G-DLM-VEIR-BLOCK-ARGS FAIL (gate)"; cat "$OUT/veir_blockargs_verify.txt"; exit 1; }
echo "G-DLM-VEIR-BLOCK-ARGS PASS"
echo "V0674-AGENT-ALL-PASS"

python3 tools/run_veir_rewrite_bench.py > "$OUT/veir_rewrite_verify.txt" 2>&1 || { echo "G-DLM-VEIR-REWRITE-LEARN FAIL"; cat "$OUT/veir_rewrite_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-REWRITE-LEARN PASS" "$OUT/veir_rewrite_verify.txt" || { echo "G-DLM-VEIR-REWRITE-LEARN FAIL (gate)"; cat "$OUT/veir_rewrite_verify.txt"; exit 1; }
echo "G-DLM-VEIR-REWRITE-LEARN PASS"
echo "V0675-AGENT-ALL-PASS"

python3 tools/run_veir_derive_bench.py > "$OUT/veir_derive_verify.txt" 2>&1 || { echo "G-DLM-VEIR-REWRITE-DERIVE FAIL"; cat "$OUT/veir_derive_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-REWRITE-DERIVE PASS" "$OUT/veir_derive_verify.txt" || { echo "G-DLM-VEIR-REWRITE-DERIVE FAIL (gate)"; cat "$OUT/veir_derive_verify.txt"; exit 1; }
echo "G-DLM-VEIR-REWRITE-DERIVE PASS"
echo "V0676-AGENT-ALL-PASS"

python3 tools/run_veir_mixed_bench.py > "$OUT/veir_mixed_verify.txt" 2>&1 || { echo "G-DLM-VEIR-MIXED-DERIVE FAIL"; cat "$OUT/veir_mixed_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-MIXED-DERIVE PASS" "$OUT/veir_mixed_verify.txt" || { echo "G-DLM-VEIR-MIXED-DERIVE FAIL (gate)"; cat "$OUT/veir_mixed_verify.txt"; exit 1; }
echo "G-DLM-VEIR-MIXED-DERIVE PASS"
echo "V0677-AGENT-ALL-PASS"

python3 tools/run_veir_law_bench.py > "$OUT/veir_law_verify.txt" 2>&1 || { echo "G-DLM-VEIR-LAW-DERIVE FAIL"; cat "$OUT/veir_law_verify.txt"; exit 1; }
grep -qF "G-DLM-VEIR-LAW-DERIVE PASS" "$OUT/veir_law_verify.txt" || { echo "G-DLM-VEIR-LAW-DERIVE FAIL (gate)"; cat "$OUT/veir_law_verify.txt"; exit 1; }
echo "G-DLM-VEIR-LAW-DERIVE PASS"
echo "V0678-AGENT-ALL-PASS"

python3 tools/run_web_provenance_bench.py > "$OUT/web_provenance_verify.txt" 2>&1 || { echo "G-DLM-WEB-PROVENANCE-SURVIVAL FAIL"; cat "$OUT/web_provenance_verify.txt"; exit 1; }
grep -qF "G-DLM-WEB-PROVENANCE-SURVIVAL PASS" "$OUT/web_provenance_verify.txt" || { echo "G-DLM-WEB-PROVENANCE-SURVIVAL FAIL (gate)"; cat "$OUT/web_provenance_verify.txt"; exit 1; }
echo "G-DLM-WEB-PROVENANCE-SURVIVAL PASS"
echo "V0679-AGENT-ALL-PASS"

python3 tools/run_rewrite_cert_bench.py > "$OUT/rewrite_cert_verify.txt" 2>&1 || { echo "G-DLM-REWRITE-CERT-LIFECYCLE FAIL"; cat "$OUT/rewrite_cert_verify.txt"; exit 1; }
grep -qF "G-DLM-REWRITE-CERT-LIFECYCLE PASS" "$OUT/rewrite_cert_verify.txt" || { echo "G-DLM-REWRITE-CERT-LIFECYCLE FAIL (gate)"; cat "$OUT/rewrite_cert_verify.txt"; exit 1; }
echo "G-DLM-REWRITE-CERT-LIFECYCLE PASS"
echo "V0680-AGENT-ALL-PASS"
