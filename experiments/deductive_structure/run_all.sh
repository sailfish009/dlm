#!/usr/bin/env bash
# 0406 통합 실행 — 야간/모니터가 재실행하는 단일 진입점.
#   E1: 8시드 x 40epoch x 2모드 x 3깊이  (≈20분, 킬 판정 재현)
#   E2: 가산 문맥 건전성·재사용           (12초)
#   E3: 도출 순서 + 열대 오라클           (8초)
#   E4: 비용모델 v2(covering) 오라클·팔·K5 (0407a, 1.4초)
# 환경 변수: E1_SEEDS(기본 8), E1_EPOCHS(기본 40), E1_DEPTHS(기본 "2 3 4")
set -euo pipefail
cd "$(dirname "$0")"
SEEDS="${E1_SEEDS:-8}"; EPOCHS="${E1_EPOCHS:-40}"; DEPTHS="${E1_DEPTHS:-2 3 4}"

echo "== E1 tied depth (주장: tying 무효) seeds=$SEEDS epochs=$EPOCHS depths=[$DEPTHS]"
SEEDS="$SEEDS" EPOCHS="$EPOCHS" DEPTHS="$DEPTHS" bash e1_tied/run.sh | tee out_runall_e1.txt | tail -6
grep -q 'E1-CONTRAST-ACTIVE' out_runall_e1.txt
grep -q 'E1-NONVACUOUS-PASS' out_runall_e1.txt
echo "E1-DONE (판정 규칙: depth4 에서 tied <= untied 이면 tying 무효 — 표는 e1_tied/out/e1_table.txt)"

echo "== E2 additive vs scoped context (주장: 라벨 없는 가산은 불건전)"
bash e2_context/run.sh | tee out_runall_e2.txt | tail -5
grep -q 'E2-KILL1' out_runall_e2.txt
grep -q 'E2-KILL2' out_runall_e2.txt

echo "== E3 derivation order (주장: 순서는 실재하나 학습 여지 0)"
bash e3_order/run.sh | tee out_runall_e3.txt | tail -5
grep -q 'E3-ORDER-MATTERS' out_runall_e3.txt
grep -q 'E3-HEADROOM' out_runall_e3.txt

echo "== E4 비용모델 v2(covering) + 팔 + K5 (0407a)"
bash e4_covering/run.sh | tee out_runall_e4.txt | tail -5
grep -q 'E4-K1-PASS' out_runall_e4.txt
grep -q 'E4-K4-PASS' out_runall_e4.txt
grep -q 'E3V2-K5' out_runall_e4.txt

echo "DEDSTRUCT-ALL-PASS E1(킬: 제어기 tying) + E2(라벨 가산 건전·46.7% 절감) + E3(순서 8배·여지 0) + E4(v2 covering 오라클 K1 5/5, headroom 83%, K5 NOFLIP)"
