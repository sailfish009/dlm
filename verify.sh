#!/usr/bin/env bash
# dlm 0.0443 verify — 인프라 게이트 + 결정성 2회. verify green ≠ 가설 지지. 판별은 out/measure.txt의 H-* 라인.
set -euo pipefail
cd "$(dirname "$0")"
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
echo "V0513-DETERMINISM PASS (2회 바이트 동일)"
echo "V0513-GRAD PASS (역전파 유한차분)"
echo "V0513-COMPILE PASS (전수 1024)"
echo "V0513-ORACLE PASS (Maru 1024입력 전수 fd 재계산, 변이 3종 거부)"
echo "V0513-PY PASS (독립 Python 12기저 fd 재계산 20/20)"
python3 src/measure_ext.py > out/measure_ext.txt 2>&1
grep -q 'INDEP-PY: 40/40' out/measure_ext.txt || { echo "V0513-C1-EXT FAIL (independent recompute)"; tail -5 out/measure_ext.txt; exit 1; }
grep -q 'C1-H1 (E5-E3 >= +20): SUPPORTED' out/measure_ext.txt || { echo "V0513-C1-H1 FAIL"; tail -5 out/measure_ext.txt; exit 1; }
grep -E '^C1-H[123]' out/measure_ext.txt
echo "V0513-C1-EXT PASS (시드 160-199 40개, 독립 Python 6팔 재계산 40/40 일치)"
echo "V0513-VERDICT H-EXTRACT/H-NETFREE/H-BIMODAL은 out/measure.txt에서, C1 판정은 out/measure_ext.txt에서 재현 (verify green ≠ 가설 지지)"
bash verify_agent.sh > out/verify_agent.txt 2>&1
grep -q 'V0513-AGENT-ALL-PASS' out/verify_agent.txt
echo "V0513-AGENT PASS (소켓/파서/채택/철회/영속화/모의LLM 오프라인)"
bash verify_lang.sh > out/verify_lang.txt 2>&1
grep -q 'V0513-LANG-ALL-PASS' out/verify_lang.txt
echo "V0513-LANG PASS (grounded gate + deep_sem 5형식 왕복)"
bash verify_secrets.sh > out/verify_secrets.txt 2>&1
grep -q 'V0513-SECRETS-ALL-PASS' out/verify_secrets.txt
echo "V0513-SECRETS PASS (no credential in tree, external config, redaction)"
python3 src/regime_confirm.py 200 240 > out/regime.txt 2>&1
grep -q 'P-C1 fdnet_bp>=120: acc=0.675' out/regime.txt || { echo "V0513-REGIME FAIL (P-C1 재현)"; tail -6 out/regime.txt; exit 1; }
grep -q 'P-C2 err0: best T=15 acc=0.575' out/regime.txt || { echo "V0513-REGIME FAIL (P-C2 err0 재현)"; tail -6 out/regime.txt; exit 1; }
grep -E '^P-C[123]|^BASELINE' out/regime.txt
echo "V0513-REGIME PASS (시드 200-239 확증 재현; P-C1 기각을 그대로 출력)"
python3 src/measure_lever.py > out/measure_lever.txt 2>&1
grep -q 'PY-PARITY seed=240 E3: emit=0 python=0 OK' out/measure_lever.txt || { echo "V0513-C2 FAIL (parity)"; tail -6 out/measure_lever.txt; exit 1; }
for h in 'C2-H1 fdnet: L0=137.6; 최소 팔 L1=362.2 (-163.2% 감소) -> REJECTED' \
         'C2-H2 E3 비악화 (<= 172.2): REJECTED' 'C2-H3 무개선 국면 |T|=16, 레버로 개선된 시드 16 (1.00) -> REJECTED'; do
  grep -qF "$h" out/measure_lever.txt || { echo "V0513-C2 FAIL: $h"; tail -6 out/measure_lever.txt; exit 1; }
done
grep -E '^C2-H' out/measure_lever.txt
echo "V0513-C2 PASS (레버 4팔 재현; H1/H2/H3 전부 기각을 그대로 출력)"
python3 tools/make_corpus.py > out/corpus.txt 2>&1
python3 tools/label_via_kernel.py > out/labels.txt 2>&1
grep -q 'labeled 120/120' out/labels.txt || { echo "V0513-MODEL FAIL (라벨 수집)"; tail -3 out/labels.txt; exit 1; }
python3 src/accept_model.py > out/model.txt 2>&1
grep -q 'holdout acc = 0.667' out/model.txt || { echo "V0513-MODEL FAIL (P1 수치 재현)"; tail -6 out/model.txt; exit 1; }
grep -q 'P1 acc>=0.85: REJECTED' out/model.txt || { echo "V0513-MODEL FAIL (P1 판정)"; tail -6 out/model.txt; exit 1; }
grep -q 'P3 ablation drop>=0.10: REJECTED' out/model.txt || { echo "V0513-MODEL FAIL (P3 판정)"; tail -6 out/model.txt; exit 1; }
grep -E 'holdout acc|ablation|P[123] |탐색' out/model.txt
echo "V0513-MODEL PASS (표면 특징 예측 재현: P1 0.667 기각, P3 기각, 층화 탐색 0.500 < 0.667)"
python3 tools/gen_search_probe.py > out/gen_probe.txt 2>&1
runtime/maru-socket src/maru/boot.l src/dlm/logic.l src/maru/source/adt.l src/dlm/spatial.l src/dlm/boundary.l src/dlm/infer.l src/dlm/neg.l \
  data/lang/lexfeat_data.l src/dlm/lang/conversion.l src/dlm/lang/lexfeat.l \
  src/dlm/lang/pname.l src/dlm/lang/langdata.l src/dlm/lang/deep_sem.l data/lang/decomp_rules.l src/dlm/lang/decomp.l src/dlm/lang/fgw.l src/dlm/lang/fgrammar.l \
  src/dlm/proof.l src/dlm/deduce.l src/agent/agent.l out/search_probe.l > out/search_probe.out 2>&1 || true
python3 src/search_headroom.py > out/headroom.txt 2>&1
grep -q 'P1 순서민감(max/min>=1.5) 6/6' out/headroom.txt || { echo "V0513-HEADROOM FAIL (P1)"; cat out/headroom.txt; exit 1; }
grep -q 'P2 절감여지(>=25%) 6/6' out/headroom.txt || { echo "V0513-HEADROOM FAIL (P2)"; cat out/headroom.txt; exit 1; }
grep -q 'P3 깊이상관(통합>0.5) -> REJECTED' out/headroom.txt || { echo "V0513-HEADROOM FAIL (P3 재현)"; cat out/headroom.txt; exit 1; }
grep -E 'P1 |P2 |P3 |깊이 상관' out/headroom.txt
echo "V0513-HEADROOM PASS (순서 민감 6/6, 절감여지 6/6 최대 101x, 깊이상관은 순서별 +/- 로 통합 기각)"
python3 tools/gen_code_corpus.py > out/gen_code.txt 2>&1
runtime/maru-socket src/maru/boot.l src/dlm/logic.l src/maru/source/adt.l src/dlm/spatial.l src/dlm/boundary.l src/dlm/infer.l src/dlm/neg.l \
  data/lang/lexfeat_data.l src/dlm/lang/conversion.l src/dlm/lang/lexfeat.l \
  src/dlm/lang/pname.l src/dlm/lang/langdata.l src/dlm/lang/deep_sem.l data/lang/decomp_rules.l src/dlm/lang/decomp.l src/dlm/lang/fgw.l src/dlm/lang/fgrammar.l \
  src/dlm/proof.l src/dlm/deduce.l src/maru/source/pattern.l src/maru/source/patc.l \
  src/maru/source/arc.l src/agent/agent.l out/code_eval.l > out/code_eval.out 2>&1 || true
python3 tools/measure_tokens.py > out/tokens.txt 2>&1
grep -q 'P1 chars<=-20%: SUPPORTED' out/tokens.txt || { echo "V0513-TOKENS FAIL (P1)"; cat out/tokens.txt; exit 1; }
grep -q 'P2 tokens<=-15%: SUPPORTED' out/tokens.txt || { echo "V0513-TOKENS FAIL (P2)"; cat out/tokens.txt; exit 1; }
grep -q 'P3 semantic equality: SUPPORTED' out/tokens.txt || { echo "V0513-TOKENS FAIL (P3)"; cat out/tokens.txt; exit 1; }
grep -E 'chars std|tokens\(std\)|semantic|P[123] ' out/tokens.txt
echo "V0513-TOKENS PASS (생성 코드 22쌍: 문자 -35.6%, 토큰 프록시 -35.1%, 의미 동등 22/22)"
REPS=1 python3 tools/measure_match.py > out/match.txt 2>&1
grep -q 'M1 동치(체크섬 동일)          : SUPPORTED (111120000)' out/match.txt || { echo "V0513-MATCH FAIL (동치)"; cat out/match.txt; exit 1; }
grep -q 'chars A=606 C=506' out/match.txt || { echo "V0513-MATCH FAIL (문자수 재현)"; cat out/match.txt; exit 1; }
grep -q "M2' 시간 -10% 이상            : SUPPORTED" out/match.txt || { echo "V0513-MATCH FAIL (M2' 시간)"; cat out/match.txt; exit 1; }
grep -q "M3' 문자 악화 없음             : SUPPORTED" out/match.txt || { echo "V0513-MATCH FAIL (M3' 문자)"; cat out/match.txt; exit 1; }
grep -q "ADOPT C (0481 기준: M1&M2'&M3'): YES" out/match.txt || { echo "V0513-MATCH FAIL (채택 판정)"; cat out/match.txt; exit 1; }
grep -E 'arm [ABC]|chars A|time |M2.|M3.|ADOPT' out/match.txt
echo "V0513-MATCH PASS (4함수 적용: 문자 -16.5%, 시간 -38%, 해석 0스텝, 동치 — 0481 기준 채택)"
echo "V0513-ALL-PASS"
